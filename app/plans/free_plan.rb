class FreePlan < ApplicationPlan
  def seats
    hard_limit quantity: account.users.count, maximum: 2
  end

  def items
    hard_limit quantity: account.items.count, maximum: 100
  end

  def magic_labels
    enable
  end

  def custom_fields
    disable
  end

  def upgrade
    plan HomePlan
  end
end
