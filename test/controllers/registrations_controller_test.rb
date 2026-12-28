require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "new" do
    get new_registration_path
    assert_response :success
  end

  test "create with valid details signs the user in" do
    assert_difference -> { User.count }, 1 do
      sign_up
    end

    assert_redirected_to home_path
    assert cookies[:session_id].present?

    follow_redirect!
    assert_response :success
  end

  test "create ignores attributes that are not on the form" do
    sign_up username: "chosen_by_attacker"

    assert_match(/\Auser_\d+\z/, User.find_by!(email_address: "new@example.com").username)
  end

  test "create with mismatched passwords shows an error and keeps the email" do
    assert_rejected :password_confirmation, "Password confirmation doesn't match the password.", password_confirmation: "different-password"
    assert_select "input[type=email][value=?]", "new@example.com"
  end

  test "create with a weak password shows an error" do
    assert_rejected :password, "Password needs at least 8 characters, an uppercase letter, and a number", password: "short", password_confirmation: "short"
  end

  test "create with empty fields shows an error for each" do
    assert_rejected :email_address, "Email address can't be blank", email_address: "", password: "", password_confirmation: ""
    assert_field_error :password, "Password can't be blank."
  end

  test "create with an email that is already registered shows an error" do
    assert_rejected :email_address, "Email address has already been taken", email_address: users(:one).email_address.upcase
  end

  private
    def sign_up(**overrides)
      post registration_path, params: {
        email_address: "new@example.com", password: "Long-enough1", password_confirmation: "Long-enough1", **overrides
      }
    end

    def assert_rejected(field, message, **overrides)
      assert_no_difference -> { User.count } do
        sign_up(**overrides)
      end

      assert_response :unprocessable_content
      assert_field_error field, message
      assert cookies[:session_id].blank?
    end
end
