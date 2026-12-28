class AddStripeIdToSubscriptions < ActiveRecord::Migration[8.1]
  def change
    add_column :subscriptions, :stripe_id, :string
    add_index :subscriptions, :stripe_id, unique: true
  end
end
