require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = User.take }

  test "new" do
    get new_password_path
    assert_response :success
  end

  test "create" do
    post passwords_path, params: { email_address: @user.email_address }
    assert_enqueued_email_with PasswordsMailer, :reset, args: [ @user ]
    assert_redirected_to new_session_path

    follow_redirect!
    assert_notice "Check your email for password reset instructions"
  end

  test "create for an unknown user shows an error and sends no mail" do
    post passwords_path, params: { email_address: "missing-user@example.com" }

    assert_enqueued_emails 0
    assert_response :unprocessable_content
    assert_field_error :email_address, "No account found with that email address"
    assert_select "input[type=email][value=?]", "missing-user@example.com"
  end

  test "create without a valid email address shows an error" do
    [ "", "not-an-email" ].each do |email_address|
      post passwords_path, params: { email_address: email_address }

      assert_enqueued_emails 0
      assert_response :unprocessable_content
      assert_field_error :email_address, "Enter a valid email address"
    end
  end

  test "edit" do
    get edit_password_path(@user.password_reset_token)
    assert_response :success
  end

  test "edit with invalid password reset token" do
    get edit_password_path("invalid token")
    assert_redirected_to new_password_path

    follow_redirect!
    assert_notice "reset link is invalid"
  end

  test "update" do
    assert_changes -> { @user.reload.password_digest } do
      put password_path(@user.password_reset_token), params: { password: "New-password1", password_confirmation: "New-password1" }
      assert_redirected_to new_session_path
    end

    follow_redirect!
    assert_notice "Password has been reset"
  end

  test "update with non matching passwords" do
    token = @user.password_reset_token
    assert_no_changes -> { @user.reload.password_digest } do
      put password_path(token), params: { password: "New-password1", password_confirmation: "different-password" }
    end

    assert_response :unprocessable_content
    assert_field_error :password_confirmation, "Password confirmation doesn't match the password."
  end

  test "update with a weak password" do
    assert_password_rejected "short", "Password needs at least 8 characters, an uppercase letter, and a number"
  end

  test "update with the current password" do
    @user.update!(password: "Current-password1")

    assert_password_rejected "Current-password1", "Password can't be the same as your current one"
  end

  test "update with a blank password" do
    assert_password_rejected "", "Password can't be blank"
  end

  test "update signs the user out everywhere" do
    @user.sessions.create!

    put password_path(@user.password_reset_token), params: { password: "New-password1", password_confirmation: "New-password1" }

    assert_empty @user.sessions.reload
  end

  private
    def assert_password_rejected(password, message)
      token = @user.password_reset_token

      assert_no_changes -> { @user.reload.password_digest } do
        put password_path(token), params: { password: password, password_confirmation: password }
      end

      assert_response :unprocessable_content
      assert_field_error :password, message
    end

    def assert_notice(text)
      assert_select "div", /#{text}/
    end
end
