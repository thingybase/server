# Tells somebody that they can see a borrowing list.
class Views::LoanableListMailer::Approval < Views::Mailers::Base
  def initialize(member, approver)
    @member = member
    @approver = approver
  end

  def view_template
    p { "Good news! #{@approver.name} approved your request to see “#{@member.loanable_list.name}”." }
    p { a(href: loanable_list_url(@member.loanable_list)) { "See what you can borrow" } }
  end
end
