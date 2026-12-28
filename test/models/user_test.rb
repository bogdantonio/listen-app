require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "generates a username when none is given" do
    user = User.create!(email_address: "new@example.com", password: "Long-enough1")
    assert_match(/\Auser_\d+\z/, user.username)
  end

  test "requires a password that meets every requirement" do
    assert build_user(password: "Abcdefg1").valid?

    { "Abcdef1" => "at least 8 characters", "abcdefg1" => "an uppercase letter",
      "ABCDEFG1" => "a lowercase letter", "Abcdefgh" => "a number" }.each do |password, missing|
      user = build_user(password: password)

      assert_not user.valid?
      assert_equal [ "needs #{missing}" ], user.errors[:password]
    end
  end

  test "rejects a new password equal to the current one" do
    user = build_user.tap(&:save!)

    assert_not user.update(password: "Long-enough1")
    assert user.update(password: "Different-one1")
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
      User.new(email_address: "new@example.com", password: "Long-enough1", username: "someone_new", **attributes)
    end
end
