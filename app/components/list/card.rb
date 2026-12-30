class Components::List::Card < Components::Base
  # `present` is how the native apps open the link, like "push" for a new screen.
  def initialize(title, link = nil, icon: nil, present: nil)
    @present = present
    @icon = icon
    @link = link
    @title = title
    @details = []
  end

  def detail(&content)
    @details << content
  end

  # Something to show at the end of the row, like a badge.
  def aside(&content)
    @aside = content
  end

  def view_template(&)
    vanish(&)

    div class: "group relative flex flex-row items-center gap-3 border-b border-base-300 py-2.5 last:border-b-0" do
      if @icon
        div(class: "flex size-9 shrink-0 items-center justify-center rounded-field bg-base-200") do
          render Icon.new(@icon, class: "w-5")
        end
      end

      div class: "min-w-0 flex-1" do
        div class: "font-medium" do
          if @link
            # The whole row is the link. Links in the details sit above it.
            link_to(@link, class: "after:absolute after:inset-0", data: { shell: @present }) { @title }
          else
            plain @title
          end
        end

        if @details.any?
          div(class: "text-sm text-base-content/60 [&_a]:relative [&_a]:z-10 [&_a]:underline [&_a]:underline-offset-2") do
            @details.each do |detail|
              span(class: "after:mx-1.5 after:content-['·'] last:after:content-none") { render detail }
            end
          end
        end
      end

      div(class: "shrink-0") { render @aside } if @aside

      span(class: "text-xl leading-none text-base-content/25 transition-colors group-hover:text-base-content/60", aria_hidden: "true") { "›" } if @link
    end
  end
end
