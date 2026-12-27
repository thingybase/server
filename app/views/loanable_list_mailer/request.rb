# Asks an account's owner if somebody can see their borrowing list.
class Views::LoanableListMailer::Request < Views::Mailers::Base
  def initialize(member_request)
    @member_request = member_request
  end

  def view_template
    p { "#{@member_request.user.name}, with the email address #{@member_request.user.email}, wants to see “#{@member_request.loanable_list.name}”, your Thingybase borrowing list." }
    p { a(href: new_loanable_list_member_request_review_url(@member_request)) { "Accept or decline their request" } }
  end
end
