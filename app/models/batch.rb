# Items picked from `scope` to do something with all at once.
class Batch < ApplicationModel
  attr_accessor :action, :user, :account, :scope, :uids

  validates :action, inclusion: %w[label delete]
  validate :items_are_selected

  def items = scope

  def selected?(item) = Array(uids).include?(item.uid)

  def selected_items = items.select { selected?(it) }

  def delete? = action == "delete"

  private
    def items_are_selected
      errors.add(:base, "No items are selected") if selected_items.empty?
    end
end
