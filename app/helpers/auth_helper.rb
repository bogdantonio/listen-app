module AuthHelper
  # Controllers put the messages in @errors, for example { password: [ "Enter your password" ] }.
  def field_errors(field)
    @errors.to_h.fetch(field, [])
  end

  # Input options that mark a field as invalid and link it to its messages.
  # After a failed attempt, the first invalid field gets the focus instead of the usual one.
  def field_options(field, autofocus: false, describedby: nil)
    invalid = field_errors(field).any?

    {
      autofocus: @errors.present? ? invalid : autofocus,
      aria: { invalid: (true if invalid), describedby: [ ("#{field}-error" if invalid), describedby ].compact.presence }
    }
  end
end
