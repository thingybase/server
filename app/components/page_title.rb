class Components::PageTitle < Components::Base
  def initialize(title:, subtitle: nil, icon: nil)
    @title = title
    @subtitle = subtitle
    @icon = icon
  end

  def view_template
    div class: "flex flex-col" do
      h1(class: "flex flex-row items-center gap-3 text-2xl font-semibold tracking-tight text-balance md:text-3xl") do
        render Icon.new(@icon, class: "w-7 md:w-8") if @icon
        span { render @title }
      end
      if @subtitle
        p(class: "mt-1 text-base-content/60") { render @subtitle }
      end
    end
  end
end
