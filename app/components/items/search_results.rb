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
      Panel { @search.items.each { |item| render Components::Items::Row.new(item, parent: true) } }
    end
  end
end
