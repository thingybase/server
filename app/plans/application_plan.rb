class ApplicationPlan < Superfeature::Plan
  attr_reader :account, :iap

  def initialize(account:, iap: false)
    @account = account
    @iap = iap
  end

  def pricing
    disable if iap
  end

  def global_navigation
    disable if iap
  end

  # Plans that can be moved up or down from override these.
  def upgrade
  end

  def downgrade
  end

  protected
    def plan(klass)
      klass.new account: account, iap: iap
    end
end
