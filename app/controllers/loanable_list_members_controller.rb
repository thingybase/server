class LoanableListMembersController < SuperviewController
  # Stops sharing a list with somebody.
  def destroy
    member = LoanableListMember.find(params[:id])
    authorize member
    member.destroy
    # People can remove themselves, but only the account's members can see who's on the list.
    redirect_to policy(member.account).show? ? loanable_list_members_url(member.loanable_list) : accounts_url, notice: "Person removed from list"
  end
end
