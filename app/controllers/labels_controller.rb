class LabelsController < AccountController
  def show
    @label = Label.find_resource(params[:id])
    @account = @label.account
    authorize @label
    redirect_to label_standard_url(@label, format: params[:format])
  end
end
