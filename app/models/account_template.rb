# Sets up a new account with items to start from. Subclasses add them in `build`.
class AccountTemplate < ApplicationModel
  validates :name, presence: true
  validates :account, presence: true

  delegate :user, :user=, :name, :name=, to: :account

  def self.policy_class
    AccountPolicy
  end

  def save
    return false if invalid?

    account.transaction do
      build
      account.save!
    end
  end

  def account
    @account ||= Account.new
  end

  # Adds items with `builder`.
  def build
  end

  private
    def builder
      ItemBuilder.new(user: user, account: account, scope: account.items)
    end
end
