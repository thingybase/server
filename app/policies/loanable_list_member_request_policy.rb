class LoanableListMemberRequestPolicy < MemberRequestPolicy
  class Scope < Scope
    def resolve
      scope.where(loanable_list: LoanableList.where(account_id: accounts_scope))
    end
  end
end
