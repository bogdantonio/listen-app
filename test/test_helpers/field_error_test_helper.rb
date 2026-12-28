module FieldErrorTestHelper
  # Checks that the message is shown and that the input points to it, so screen readers announce it.
  def assert_field_error(field, message)
    assert_select "##{field}-error", /#{Regexp.escape(message)}/
    assert_select "input[name=#{field}][aria-invalid=true][aria-describedby~='#{field}-error']", 1
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include FieldErrorTestHelper
end
