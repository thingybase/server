module Accounts::Templates
  # Creates an account from an `AccountTemplate`. Subclasses assign `@template` with
  # defaults, and define `New` and `Form`.
  class BaseController < SuperviewController
    before_action { authorize Account, :create? }

    class New < Views::Focused
      attr_accessor :template
    end

    class Form < DataForm
      def OptionField(name, hint:)
        CheckboxField name do |it|
          it.label
          it.field do |it|
            it.checkbox
            it.label { hint }
          end
        end
      end
    end

    def create
      @template.user = current_user

      if save self.class::Form.new(@template)
        deliver_emails
        redirect_to account_items_url(@template.account), notice: "Account created"
      else
        unprocessable self.class::New
      end
    end

    private
      def deliver_emails
      end
  end
end
