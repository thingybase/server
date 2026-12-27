class LabelPolicy < ItemPolicy
  def initialize(user, record)
    @user = user
    @record = record.item
  end

  def scan?
    true
  end
end
