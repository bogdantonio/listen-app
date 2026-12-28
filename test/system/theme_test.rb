require "application_system_test_case"

class ThemeTest < ApplicationSystemTestCase
  teardown { prefer_color_scheme "" }

  test "the theme follows the device setting" do
    prefer_color_scheme "light"
    visit new_session_path
    assert_equal "rgb(233, 234, 236)", page_background

    prefer_color_scheme "dark"
    assert_equal "rgb(20, 21, 23)", page_background
  end

  private
    def prefer_color_scheme(value)
      page.driver.browser.execute_cdp("Emulation.setEmulatedMedia",
        features: [ { name: "prefers-color-scheme", value: value } ])
    end

    def page_background
      evaluate_script("getComputedStyle(document.body).backgroundColor")
    end
end
