class LoanableListMailer < ApplicationMailer
  layout false

  def request_email(member_request)
    list = member_request.loanable_list

    mail(to: list.account.user.email, subject: "#{member_request.user.name} wants to see #{list.name}") do |format|
      format.html { render Views::LoanableListMailer::Request.new(member_request) }
    end
  end

  def approval_email(member, approver)
    mail(to: member.user.email, subject: "You can now see #{member.loanable_list.name} on Thingybase") do |format|
      format.html { render Views::LoanableListMailer::Approval.new(member, approver) }
    end
  end
end
