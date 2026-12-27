class LoanableItemPolicy < BaseLoanableListMemberPolicy
  class Scope < Scope
    def resolve
      scope.where(loanable_list: loanable_lists)
    end
  end
end
