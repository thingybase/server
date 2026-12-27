class HomePlan < ApplicationPlan
  def seats
    hard_limit quantity: account.users.count, maximum: 6
  end

  def items
    unlimited quantity: account.items.count
  end

  def magic_labels
    enable
  end

  def custom_fields
    enable
  end

  def downgrade
    plan FreePlan
  end
end
