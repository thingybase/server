module Accounts
  # Makes a label for something new: name it, and the next page prints it. Asking for a
  # PDF gets the label itself, which is how the apps print one without showing a page.
  class LabelsController < BaseController
    include ResourceAnalytics

    before_action do
      @item = Item.new(account: @account, user: current_user)
      authorize @item
    end

    before_action :require_room_for_items

    class Form < DataForm
      def view_template
        TextField :name do |it|
          it.label { "What's it for?" }
          it.field(autofocus: true, placeholder: "Camping gear")
        end

        CheckboxField :container do |it|
          it.field do |it|
            it.checkbox
            it.label { "It holds other things, like a box or a shelf" }
          end
        end

        Submit { "Make label" }
      end
    end

    class New < Views::Dashboard
      attr_accessor :item

      def title = "New label"
      def subtitle = "Name it, print it, stick it on"
      def icon = "tags"
      def navigation_key = "Label"

      def view_template
        render Form.new(@item, action: account_labels_path(@account))
      end
    end

    def new
      render component
    end

    def create
      if save Form.new(@item)
        redirect_to label_standard_url(@item.label, format: (:pdf if request.format.pdf?))
      elsif request.format.html?
        unprocessable New
      else
        render plain: "#{@item.errors.full_messages.to_sentence}.", status: :unprocessable_content
      end
    end

    private
      # Tracked by `ResourceAnalytics`.
      def resource = @item
  end
end
