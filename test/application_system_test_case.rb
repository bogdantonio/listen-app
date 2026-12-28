require "test_helper"

# Lets tests find icon buttons, which have an aria-label instead of visible text.
Capybara.enable_aria_label = true

# After each test, Capybara clears browser data for the origin "*", which Chrome 158 and later reject.
# Clear all cookies and the app's own storage instead.
# Remove this once a Capybara release fixes https://github.com/teamcapybara/capybara/issues/2865
module ClearDataWithoutWildcardOrigin
  private
    def execute_cdp(command, params = {})
      if command == "Storage.clearDataForOrigin" && params[:origin] == "*"
        super("Network.clearBrowserCookies")
        super(command, params.merge(origin: Capybara.current_session.server.base_url))
      else
        super
      end
    end
end
Capybara::Selenium::Driver::ChromeDriver.prepend ClearDataWithoutWildcardOrigin

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1000, 1000 ]
end
