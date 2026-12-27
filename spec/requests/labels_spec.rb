require "rails_helper"

RSpec.describe "Labels", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:item) { create(:item, account: account, user: user) }
  let(:their_item) { create(:item) }

  before { sign_in user }

  describe "scanning a label" do
    it "goes to the item" do
      get "/labels/#{item.uid}/scan"
      expect(response).to redirect_to(item_path(item))
    end

    it "goes to the item from labels with a long UUID" do
      get "/labels/#{item.uuid}/scan"
      expect(response).to redirect_to(item_path(item))
    end

    it "goes to the item from labels printed before June 20, 2020" do
      get "/labels/#{item.uuid}"
      expect(response).to redirect_to(item_path(item))
    end

    it "goes to items that somebody else on the account added" do
      theirs = create(:item, account: account, user: account.add_user(create(:user)))
      get "/labels/#{theirs.uid}/scan"
      expect(response).to redirect_to(item_path(theirs))
    end

    it "doesn't show items in another account" do
      get "/labels/#{their_item.uid}/scan"
      follow_redirect!
      expect(response).to have_http_status(:forbidden)
    end

    it "isn't found after the item is deleted" do
      item.destroy
      get "/labels/#{item.uid}/scan"
      expect(response).to have_http_status(:not_found)
    end

    it "asks people to log in" do
      delete session_path
      get "/labels/#{item.uid}/scan"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /labels/:id" do
    it "redirects to the standard label" do
      get label_path(item.label)
      expect(response).to redirect_to(label_standard_url(item.label))
    end

    it "is forbidden in another account" do
      get label_path(their_item.label)
      expect(response).to have_http_status(:forbidden)
    end
  end

  %i[label_standard_path label_jumbo_path label_code_path].each do |path|
    describe path do
      it "shows the label" do
        get public_send(path, item.label)
        expect(response.body).to include(public_send(path, item.label, format: :png))
      end

      it "prints the label" do
        get public_send(path, item.label, format: :pdf)
        expect(response.body).to start_with("%PDF")
      end

      it "is forbidden in another account" do
        get public_send(path, their_item.label, format: :pdf)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  it "renders a PNG preview" do
    skip "Ghostscript isn't installed" unless system("which gs", out: File::NULL)
    get label_standard_path(item.label, format: :png)
    expect(response.body.b).to start_with("\x89PNG".b)
  end

  describe "printing lots of labels" do
    def pages = response.body.b[%r{/Count (\d+)}, 1].to_i

    it "prints one for each item" do
      other = create(:item, account: account, user: user)
      get "/labels/#{item.uid},#{other.uid}.pdf"
      expect(pages).to eq(2)
    end

    it "leaves out items in another account" do
      get "/labels/#{item.uid},#{their_item.uid}.pdf"
      expect(pages).to eq(1)
    end

    it "isn't found when they're all in another account" do
      get "/labels/#{their_item.uid},#{create(:item).uid}.pdf"
      expect(response).to have_http_status(:not_found)
    end
  end

  # Labels that are already printed only work if this never changes.
  it "prints QR codes that go to the scan page" do
    generator = LabelGenerator.batch([ item.label ], size: "standard")
    expect(generator.labels.first.url).to end_with("/labels/#{item.uid}/scan")
  end
end
