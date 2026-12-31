# frozen_string_literal: true

# A word or two that flags something. Yellow is for "look at this"; red is for "too late".
#
#   Badge(:error) { "Expired" }
class Components::Badge < Components::Base
  TONES = { accent: "badge-accent", error: "badge-error", quiet: "badge-ghost" }.freeze

  def initialize(tone = :quiet)
    @tone = TONES.fetch(tone)
  end

  def view_template(&)
    span(class: [ "badge badge-sm whitespace-nowrap", @tone ], &)
  end
end
