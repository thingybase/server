# frozen_string_literal: true

# Tiles side by side: one across on a phone, up to three in a wide window.
class Components::Tiles < Components::Base
  def view_template(&)
    div(class: "grid grid-cols-1 gap-2 sm:grid-cols-2 lg:grid-cols-3", &)
  end
end
