# Shown instead of a form for adding items when the account's plan doesn't allow any more.
class Views::ItemLimit < Views::Dashboard
  attr_accessor :created_item

  def subtitle = "You can't add more items"
  def icon = "chest-open"

  def view_template
    render Components::Items::Created.new(@created_item) if @created_item
    render Components::Items::LimitReached.new(@account)
  end
end
