require "rails_helper"

RSpec.describe "Labels", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:item) { create(:item, account: account, user: user) }

  before { sign_in user }

  describe "GET /labels/:id/scan" do
    it "redirects a scanned QR code to its item" do
      get scan_label_path(item.label)
      expect(response).to redirect_to(item_path(item))
    end
  end

  describe "GET /labels/:id" do
    it "redirects to the standard label" do
      get label_path(item.label)
      expect(response).to redirect_to(label_standard_url(item.label))
    end
  end

  describe "GET /labels/:id/standard" do
    it "renders the label page" do
      get label_standard_path(item.label)
      expect(response).to have_http_status(:ok)
    end

    it "renders a printable PDF" do
      get label_standard_path(item.label, format: :pdf)
      expect(response.body).to start_with("%PDF")
    end

    it "renders a PNG preview" do
      skip "Ghostscript isn't installed" unless system("which gs", out: File::NULL)
      get label_standard_path(item.label, format: :png)
      expect(response.body.b).to start_with("\x89PNG".b)
    end
  end
end
