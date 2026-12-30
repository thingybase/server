# frozen_string_literal: true

# A bordered box that holds rows, with a hairline between each.
#
#   Panel { @people.each { |person| Row(person.name, person) } }
class Components::Panel < Components::Base
  def initialize(**attributes)
    @attributes = attributes
  end

  def view_template(&)
    div(**mix({ class: "rounded-box border border-base-300 px-4" }, @attributes), &)
  end
end
