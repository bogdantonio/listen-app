require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "generates a username when none is given" do
    user = User.create!(email_address: "new@example.com", password: "long-enough")
    assert_match(/\Auser_\d+\z/, user.username)
  end

  test "requires a password of at least 8 characters" do
    assert_not build_user(password: "a" * 7).valid?
    assert build_user(password: "a" * 8).valid?
  end

  test "can be updated without changing the password" do
    assert users(:one).update(username: "renamed")
  end

  test "rejects a username that differs only by case" do
    user = build_user(username: users(:one).username.upcase)

    assert_not user.valid?
    assert user.errors.of_kind?(:username, :taken)
  end

  test "the database rejects duplicate usernames" do
    user = build_user(username: users(:one).username.upcase)

    assert_raises(ActiveRecord::RecordNotUnique) { user.save!(validate: false) }
  end

  private
    def build_user(**attributes)
      User.new(email_address: "new@example.com", password: "long-enough", username: "someone_new", **attributes)
    end
end
