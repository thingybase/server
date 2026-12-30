class Components::Items::SearchResults < Components::Base
  # `within` is the name of the account or container being searched.
  def initialize(search, within:)
    @search = search
    @within = within
  end

  def view_template
    return if @search.phrase.blank?

    # Loaded once, with what each is kept in.
    items = @search.items.includes(:parent).sort_by { it.name.downcase }

    if items.empty?
      p { "Could not find anything matching “#{@search.phrase}” in #{@within}." }
    else
      Panel { items.each { |item| render Components::Items::Row.new(item, parent: true) } }
    end
  end
end
