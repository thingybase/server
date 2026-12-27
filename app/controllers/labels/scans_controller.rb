module Labels
  # Where the QR code on a label goes. Labels are stuck to people's things, so the URLs that
  # lead here have to work forever.
  class ScansController < SuperviewController
    def show
      item = find_item(params[:label_id])
      authorize item, :scan?
      redirect_to item
    end

    private
      # Early labels have a long UUID in their URL, and later ones have a short one.
      def find_item(id)
        id.match?(UuidField::GUID_REGEXP) ? Item.find_by!(uuid: id) : Item.find_resource(id)
      end
  end
end
