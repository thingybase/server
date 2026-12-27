module LoanableLists
  # People the list is shared with.
  class LoanableListMembersController < BaseController
    class Index < View
      register_value_helper :policy

      attr_accessor :members, :member_requests

      def breadcrumb_template = crumbs("People")

      def action_template
        LinkButton(new_loanable_list_member_path(@loanable_list), :primary) { "+ Invite people" }
      end

      def view_template
        p { "This list isn't shared with anybody yet." } if @members.empty? && @member_requests.empty?

        div do
          @members.each do |member|
            person member, "Member", "Approved" do |card|
              card.detail { delete(member, confirm: "Stop sharing this list with #{member.user.name}?", class: "link") { "Remove" } } if policy(member).destroy?
            end
          end
          @member_requests.each do |request|
            person request, "Pending request", "Asked", (new_loanable_list_member_request_review_path(request) if policy(@loanable_list).edit?)
          end
        end
      end

      def person(record, role, event, link = nil)
        render Components::List::Card.new(record.user.name, link, icon: "mailer") do |card|
          card.detail { role }
          card.detail do
            plain "#{event} "
            local_time_ago record.created_at
          end
          yield card if block_given?
        end
      end
    end

    class New < View
      def breadcrumb_template
        crumbs "Invite" do |it|
          it.crumb { a(href: loanable_list_members_path(@loanable_list)) { "People" } }
        end
      end

      def view_template
        render Components::InvitationLink.new(new_loanable_list_access_request_url(@loanable_list),
          hint: "People can only ask to see this list from the invitation link. We'll email you when they do, and you can decide if you want to add them.")
      end
    end

    def index
      @members = policy_scope(@loanable_list.members).includes(:user)
      @member_requests = policy_scope(@loanable_list.member_requests).includes(:user)
      render component
    end
  end
end
