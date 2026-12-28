require "application_system_test_case"

class AuthenticationTest < ApplicationSystemTestCase
  PASSWORD = "Long-enough1"

  test "signing up" do
    visit new_registration_path
    fill_in "Email address", with: "new@example.com"
    fill_in "Password", with: PASSWORD
    fill_in "Confirm password", with: PASSWORD
    click_button "Create account"

    assert_text "Welcome, user_"
  end

  test "password requirements update while typing" do
    visit new_registration_path
    assert_requirements met: [], unmet: []

    fill_in "Password", with: "abc"
    assert_requirements met: [ "A lowercase letter" ], unmet: [ "At least 8 characters", "An uppercase letter", "A number" ]

    fill_in "Password", with: PASSWORD
    assert_requirements met: [ "At least 8 characters", "An uppercase letter", "A lowercase letter", "A number" ], unmet: []
  end

  test "showing and hiding a password" do
    visit new_session_path
    fill_in "Password", with: PASSWORD
    assert_field "Password", type: "password"

    click_button "Show password"
    assert_field "Password", type: "text", with: PASSWORD

    click_button "Hide password"
    assert_field "Password", type: "password", with: PASSWORD
  end

  test "submitting empty fields shows an error under each field instead of browser popups" do
    visit new_session_path
    click_button "Log in"
    assert_field_error "Email address", "Enter your email address."
    assert_field_error "Password", "Enter your password."

    visit new_password_path
    click_button "Send reset instructions"
    assert_field_error "Email address", "Enter a valid email address."

    visit new_registration_path
    click_button "Create account"
    assert_field_error "Email address", "Email address can't be blank."
    assert_field_error "Password", "Password can't be blank."
  end

  test "the first field with an error gets the focus" do
    visit new_session_path
    fill_in "Email address", with: "new@example.com"
    click_button "Log in"

    assert_field_error "Password", "Enter your password."
    assert_field "Password", focused: true
  end

  test "resetting a password" do
    user = User.create!(email_address: "new@example.com", password: PASSWORD)

    visit edit_password_path(user.password_reset_token)
    reset_password_to PASSWORD
    assert_field_error "New password", "Password can't be the same as your current one."

    reset_password_to "Different-one1"
    assert_selector "[role=status]", text: "Password has been reset."

    fill_in "Email address", with: user.email_address
    fill_in "Password", with: "Different-one1"
    click_button "Log in"
    assert_text "Welcome, #{user.username}"
  end

  private
    def reset_password_to(password)
      fill_in "New password", with: password
      fill_in "Confirm new password", with: password
      click_button "Update password"
    end

    def assert_field_error(label, text)
      assert_selector ".form-group", text: label do |group|
        group.has_css?("input[aria-invalid=true]") && group.has_css?(".field-error", text: text)
      end
    end

    def assert_requirements(met:, unmet:)
      assert_selector ".password-requirements .met", count: met.size
      assert_selector ".password-requirements .unmet", count: unmet.size
      met.each { |text| assert_selector ".password-requirements .met", text: text }
      unmet.each { |text| assert_selector ".password-requirements .unmet", text: text }
    end
end
