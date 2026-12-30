module Labels
  # Base for the kinds of labels that can be printed for an item.
  class BaseController < AccountController
    include PreviewablePdf

    before_action do
      @label = Label.find_resource(params[:label_id])
      @account = @label.account
      authorize @label
    end

    class Show < Views::Dashboard
      include Phlex::Rails::Helpers::URLFor

      attr_accessor :label

      def title = @label.text
      def icon = @label.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@label.item) { "Label" }
      end

      def toolbar_template(bar)
        bar.primary "Print", url_for(format: :pdf), icon: "printer", present: nil, data: { label_tape: LabelGenerator::TAPE }
      end

      def view_template
        Tab class: "tabs-box" do |it|
          it.tab(label_standard_path(@label)) { "Standard" }
          it.tab(label_jumbo_path(@label)) { "Jumbo" }
          it.tab(label_code_path(@label)) { "Handwritten" }
        end

        render Components::LabelPreview.new(url_for(format: :png), alt: "Label for #{@label.text}")
      end
    end
  end
end
