require "test_helper"

class PasswordsMailerTest < ActionMailer::TestCase
  test "reset" do
    user = users(:one)
    email = PasswordsMailer.reset(user)

    assert_equal [ user.email_address ], email.to
    assert_equal "Reset your Listen password", email.subject

    [ email.html_part, email.text_part ].each do |part|
      body = part.decoded
      token = body[%r{http://example\.com/passwords/([^/"\s]+)/edit}, 1]

      assert_equal user, User.find_by_password_reset_token(token)
      assert_includes body, "expires in 15 minutes"
    end
  end
end
