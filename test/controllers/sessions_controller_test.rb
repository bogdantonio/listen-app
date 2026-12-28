require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = User.take }

  test "new" do
    get new_session_path
    assert_response :success
  end

  test "create with valid credentials" do
    post session_path, params: { email_address: @user.email_address, password: "password" }

    assert_redirected_to home_path
    assert cookies[:session_id]
  end

  test "create with invalid credentials" do
    post session_path, params: { email_address: @user.email_address, password: "wrong" }

    assert_response :unprocessable_content
    assert_nil cookies[:session_id]
    assert_select "[role=alert]", /Email address or password is incorrect/
    assert_select "input[type=email][value=?]", @user.email_address
  end

  test "create with an empty field shows an error and keeps the email" do
    post session_path, params: { email_address: @user.email_address, password: "" }

    assert_response :unprocessable_content
    assert_select "[role=alert]", /Enter your password/
    assert_select "input[type=email][value=?]", @user.email_address
  end

  test "create without an email address shows an error" do
    post session_path, params: { email_address: "", password: "password" }

    assert_response :unprocessable_content
    assert_select "[role=alert]", /Enter your email address/
  end

  test "destroy" do
    sign_in_as(User.take)

    delete session_path

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
  end
end
