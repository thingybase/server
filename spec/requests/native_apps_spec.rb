require "rails_helper"

# What the pages say to the native apps. A browser ignores all of it.
RSpec.describe "Native apps", type: :request do
  let(:user) { create(:user) }
  let(:account) { create(:account, user: user) }
  let(:lamp) { create(:item, account: account, user: user, name: "Lamp") }

  before { sign_in user }

  def page = Nokogiri::HTML5(response.body)

  it "draws the account's navigation as tabs" do
    get account_items_path(account)
    expect(page.css("nav[data-shell-tabs] a[data-shell-tab]").map { it["data-shell-tab"] }).to eq(%w[items search label people dashboard profile])
  end

  it "leaves people off of an iPhone's tabs, which is for scanning and labelling" do
    get account_items_path(account), headers: { "User-Agent" => "Mozilla/5.0 (iPhone; CPU iPhone OS 27_0 like Mac OS X) Mobile/15E148 ThingybaseShell/3" }
    expect(page.css("a[data-shell-tab]").map { it["data-shell-tab"] }).to eq(%w[items search label dashboard profile])
  end

  it "adds tabs for a move and a borrowing list" do
    create(:move, account: account, user: user)
    create(:loanable_list, account: account, user: user)
    get account_items_path(account)
    expect(page.css("a[data-shell-tab]").map { it["data-shell-tab"] }).to include("borrowing", "moving")
  end

  it "lights the tab people are in" do
    get account_items_path(account)
    expect(page.at_css("a[data-shell-tab][aria-current=page]")["data-shell-tab"]).to eq("items")
  end

  it "sends each tab to its page" do
    get account_items_path(account)
    expect(page.at_css("a[data-shell-tab=people]")["href"]).to eq(account_people_path(account))
  end

  it "sets the profile apart as the person" do
    get account_items_path(account)
    expect(page.at_css("a[data-shell-tab=profile]").attribute("data-shell-account")).to be_present
  end

  it "opens items as new screens" do
    lamp
    get account_items_path(account)
    expect(page.at_css("a[href$='#{item_path(lamp)}']")["data-shell"]).to eq("push")
  end

  it "keeps pages clear of the tab bar" do
    get account_items_path(account)
    expect(page.at_css("main")["style"]).to include("--shell-inset-bottom")
  end

  describe "toolbar" do
  let(:garage) { create(:item, account: account, user: user, name: "Garage", container: true) }

  def items = page.css("header[data-shell-chrome=header] [data-shell-item]")

  it "names the page for the app's bar" do
    get item_path(garage)
    expect(page.at_css("header[data-shell-chrome=header]")["data-shell-title"]).to eq("Garage")
  end

  it "gives the app the page's buttons" do
    get item_path(garage)
    expect(items.map { it["data-shell-label"] }).to eq([ "Add items", "Edit", "Select", "Label" ])
  end

  it "keeps the rare things in a menu in the page" do
    get item_path(garage)
    expect(page.css(".toolbar details a").map(&:text)).to eq([ "Change icon", "Search", "Copy", "Delete" ])
  end

  it "draws each button with a symbol" do
    get item_path(garage)
    expect(items.map { it["data-shell-icon"] }).to all(be_present)
  end

  it "still deletes with a confirmation" do
    get item_path(garage)
    expect(page.at_css(".toolbar details a.text-error").to_h).to include("data-turbo-method" => "delete", "data-turbo-confirm" => "Are you sure?")
  end

  it "has no toolbar on a page with no buttons" do
    get edit_item_path(garage)
    expect(items).to be_empty
  end
end

describe "sidebar" do
  let!(:garage) { create(:item, account: account, user: user, name: "Garage", container: true) }
  let!(:drill) { create(:item, account: account, user: user, name: "Drill", parent: garage) }

  it "says where the app can load the sidebar on its own" do
    get account_items_path(account)
    expect(page.at_css("aside[data-shell-sidebar]")["data-shell-pane"]).to eq(account_sidebar_path(account))
  end

  it "lists the account's top containers" do
    get account_items_path(account)
    expect(page.css("aside[data-shell-sidebar] a:not([data-shell-tab])[href='#{item_path(garage)}']").text).to eq("Garage")
  end

  it "leaves out things that aren't containers" do
    lamp
    get account_items_path(account)
    expect(page.css("aside[data-shell-sidebar] a[href='#{item_path(lamp)}']")).to be_empty
  end

  it "lights the container people are inside" do
    get item_path(drill)
    expect(page.at_css("aside[data-shell-sidebar] a:not([data-shell-tab])[aria-current=page]")["href"]).to eq(item_path(garage))
  end
end

  describe "label printer" do
    it "says how wide the tape is, so the app can print the label" do
      get label_standard_path(lamp.label)
      expect(page.at_css("a[data-shell-item=print]")["data-label-tape"]).to eq("62")
    end

    it "prints the label's PDF" do
      get label_standard_path(lamp.label)
      expect(page.at_css("a[data-shell-item=print]")["href"]).to end_with(label_standard_path(lamp.label, format: :pdf))
    end
  end

  describe "scanner" do
    it "keeps the Scan button in a template until there's a camera" do
      get account_items_path(account)
      expect(Nokogiri::HTML5.fragment(page.at_css("template[data-scan]").inner_html).at_css("a[data-scan]")["data-shell-item"]).to eq("scan")
    end

    it "leads a phone's home page with making a label" do
      get account_items_path(account)
      expect(page.at_css("a[href='#{new_account_label_path(account)}'][data-shell=push]").text).to eq("New label")
    end

    it "has no Scan button for a browser" do
      get account_items_path(account)
      expect(page.css("header[data-shell-chrome] > a[data-scan]")).to be_empty
    end
  end

  it "knows a request from the app" do
    expect(Hyperkit::Shell.app?("Mozilla/5.0 (iPhone) Mobile/15E148 ThingybaseShell/3")).to be(true)
  end
end
