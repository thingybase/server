# frozen_string_literal: true

# One thing in a list: an icon, a title, a line of details, and something at the end.
# With a link, the whole row opens it.
#
#   Row("Garage", item_path(garage), icon: "garage") do |row|
#     row.detail { "3 items" }
#     row.aside { Badge(:accent) { "Soon" } }
#   end
class Components::Row < Components::Base
  # `present` is how the native apps open the link, like "push" for a new screen.
  # Anything else goes on the link, like `data: { turbo_method: :delete }`.
  def initialize(title, link = nil, icon: nil, present: nil, **attributes)
    @title = title
    @link = link
    @icon = icon
    @attributes = mix({ class: "after:absolute after:inset-0", data: { shell: present } }, attributes)
    @details = []
  end

  def detail(&content) = @details << content

  # Something to show at the end of the row, like a badge.
  def aside(&content) = @aside = content

  def view_template(&)
    vanish(&)

    div(class: "group relative flex flex-row items-center gap-3 border-b border-base-300 py-2.5 last:border-b-0") do
      icon_template if @icon

      div(class: "min-w-0 flex-1") do
        div(class: "font-medium") { title_template }
        details_template if @details.any?
      end

      div(class: "shrink-0") { render @aside } if @aside

      span(class: "text-xl leading-none text-base-content/25 transition-colors group-hover:text-base-content/60", aria_hidden: "true") { "›" } if @link
    end
  end

  private

  def icon_template
    div(class: "flex size-9 shrink-0 items-center justify-center rounded-field bg-base-200") do
      render Components::Icon.new(@icon, class: "w-5")
    end
  end

  def title_template
    # The whole row is the link. Links in the details sit above it.
    return plain(@title) unless @link
    link_to(@link, **@attributes) { @title }
  end

  def details_template
    div(class: "text-sm text-base-content/60 [&_a]:relative [&_a]:z-10 [&_a]:underline [&_a]:underline-offset-2") do
      @details.each do |detail|
        span(class: "after:mx-1.5 after:content-['·'] last:after:content-none") { render detail }
      end
    end
  end
end
