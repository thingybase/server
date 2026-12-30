# frozen_string_literal: true

# Heading group for focused pages (sign-in, confirmations). Owns the
# title/subtitle type scale so these pages line up everywhere.
class Components::Title < Components::Base
  def initialize(title: nil, subtitle: nil)
    @title = title
    @subtitle = subtitle
  end

  def view_template(&)
    hgroup(class: "space-y-1") do
      title { @title } if @title
      subtitle { @subtitle } if @subtitle
      yield if block_given?
    end
  end

  def title(&) = h2(class: "text-2xl font-semibold tracking-tight text-balance", &)
  def subtitle(&) = h3(class: "text-base-content/60 text-pretty", &)
end
