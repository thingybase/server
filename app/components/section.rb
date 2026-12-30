# frozen_string_literal: true

# A part of a page, under a quiet heading.
#
#   Section("Use these soon") { Panel { ... } }
#
#   Section do |section|
#     section.heading { "People" }
#     section.action("Invite", new_account_invitation_path(@account))
#     ...
#   end
class Components::Section < Components::Base
  def initialize(title = nil, **attributes)
    @title = title
    @attributes = attributes
  end

  def view_template
    section(**mix({ class: "flex flex-col gap-2" }, @attributes)) do
      heading { @title } if @title
      yield self if block_given?
    end
  end

  def heading(&) = h2(class: "text-sm font-medium text-base-content/60", &)

  # A quiet link beside the heading, like "See all".
  def action(text, url, **attributes)
    a(href: url, **mix({ class: "link self-start text-sm text-base-content/60" }, attributes)) { text }
  end
end
