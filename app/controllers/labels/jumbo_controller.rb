module Labels
  class JumboController < BaseController
    private
      def prawn_document
        LabelGenerator.batch(@label, size: "large").prawn_document
      end
  end
end
