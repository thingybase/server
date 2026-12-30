class Components::Menu < Components::Base
  def initialize(title:)
    @title = title
    @items = []
  end

  def item(enabled: true, &item)
    @items << item if enabled
  end

  def view_template(&)
    vanish(&)

    details(class: "dropdown dropdown-end") do
      summary(class: "btn") { @title }
      ul(class: "menu dropdown-content z-10 mt-1 w-52 rounded-box border border-base-300 bg-base-100 p-1 shadow-lg shadow-black/5") do
        @items.each do |item|
          li(class: "dropdown-item", &item)
        end
      end
    end
  end
end
