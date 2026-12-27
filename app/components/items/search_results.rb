class Components::Items::SearchResults < Components::Base
  # `within` is the name of the account or container being searched.
  def initialize(search, within:)
    @search = search
    @within = within
  end

  def view_template
    return if @search.phrase.blank?

    if @search.empty?
      p { "Could not find anything matching “#{@search.phrase}” in #{@within}." }
    else
      div do
        @search.items.each { render Components::List::ItemCard.new(item: it, is_parent_visible: true) }
      end
    end
  end
end
