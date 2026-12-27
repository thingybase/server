module Labels
  # Prints labels for lots of items at once.
  class BatchesController < ApplicationController
    skip_after_action :verify_authorized
    after_action :verify_policy_scoped

    def show
      items = policy_scope(Item).find_resources(params[:ids].split(","))
      raise ActiveRecord::RecordNotFound if items.empty?

      pdf = LabelGenerator.batch(items.map(&:label), size: params[:size]).render_pdf
      send_data pdf, disposition: "inline", type: "application/pdf"
    end
  end
end
