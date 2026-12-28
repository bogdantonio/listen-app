require "test_helper"

class WelcomeControllerTest < ActionDispatch::IntegrationTest
  test "visitors see one login and one sign up link" do
    get root_path

    assert_response :success
    assert_select "a[href='#{new_session_path}']", 1
    assert_select "a[href='#{new_registration_path}']", 1
  end

  test "each visit shows one random photo" do
    shown = Array.new(30) do
      get root_path
      assert_select ".welcome-photo", 1
      css_select(".welcome-photo").first["alt"]
    end

    assert_operator shown.uniq.size, :>, 1
    assert_empty shown - WelcomeHelper::WELCOME_PHOTOS.pluck(:alt)
  end

  test "logged in users go to the home page" do
    sign_in_as users(:one)
    get root_path

    assert_redirected_to home_path
  end

  test "about credits every welcome photo" do
    get welcome_about_path

    assert_response :success
    WelcomeHelper::WELCOME_PHOTOS.each do |photo|
      assert_select "a[href='#{photo[:url]}'][href^='https://unsplash.com/photos/']", photo[:by]
    end
  end

  test "contact shows the contact address" do
    get welcome_contact_path

    assert_response :success
    assert_select "a[href='mailto:#{Rails.configuration.x.contact_email}']"
  end

  test "the navbar links to login, or home when logged in" do
    get welcome_about_path
    assert_select ".navbar a[href='#{new_session_path}']", "Login"

    sign_in_as users(:one)
    get welcome_about_path
    assert_select ".navbar a[href='#{home_path}']", "Home"
    assert_select ".navbar a[href='#{new_session_path}']", false
  end
end
