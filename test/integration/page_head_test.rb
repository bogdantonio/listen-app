require "test_helper"

class PageHeadTest < ActionDispatch::IntegrationTest
  IMESSAGE_BOT = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_11_1) AppleWebKit/601.2.4 (KHTML, like Gecko) " \
    "Version/9.0.1 Safari/601.2.4 facebookexternalhit/1.1 Facebot Twitterbot/1.0"

  test "every page has its own title" do
    paths = [
      root_path, welcome_about_path, welcome_contact_path, new_session_path, new_registration_path,
      new_password_path, edit_password_path(users(:one).password_reset_token)
    ]
    titles = paths.map { |path| title_of(path) }

    sign_in_as users(:one)
    titles << title_of(home_path)

    assert_equal titles.uniq, titles
    titles.each { |title| assert_includes title, "Listen" }
  end

  test "the logo on the login, sign-up and password reset pages links to the welcome page" do
    [ new_session_path, new_registration_path, new_password_path, edit_password_path(users(:one).password_reset_token) ].each do |path|
      get path
      assert_select "a.auth-logo[href='#{root_path}'] img[alt]", 1
    end
  end

  test "links have a preview with a picture that loads" do
    get root_path, headers: { "User-Agent" => IMESSAGE_BOT }

    assert_response :success
    assert_select "meta[property='og:title'][content=?]", "Listen | Your music. Your space."
    assert_select "meta[property='og:description']", 1

    image = css_select("meta[property='og:image']").first["content"]
    assert image.start_with?(root_url), "the picture needs a full address, but was #{image}"

    get image
    assert_response :success
    assert_equal "image/jpeg", response.media_type
  end

  test "outdated browsers are still turned away" do
    get root_path, headers: { "User-Agent" => IMESSAGE_BOT.split(" facebookexternalhit").first }

    assert_response :not_acceptable
  end

  private
    def title_of(path)
      get path
      assert_response :success
      css_select("title").text
    end
end
