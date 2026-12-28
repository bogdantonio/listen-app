require "test_helper"

# Lets tests find icon buttons, which have an aria-label instead of visible text.
Capybara.enable_aria_label = true

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1000, 1000 ]
end
