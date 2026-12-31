# frozen_string_literal: true

# When an item expires: a red badge once it has, a yellow one when it's close, and
# otherwise the date. `brief` says only "Expired" or "Soon", for beside a date.
class Components::Items::Expiry < Components::Base
  include Phlex::Rails::Helpers::TimeAgoInWords

  def initialize(item, brief: false)
    @expires_at = item.expires_at
    @expired = item.expired?
    @soon = item.expiring_soon?
    @brief = brief
  end

  def view_template
    if @expired
      Badge(:error) { @brief ? "Expired" : "Expired #{time_ago_in_words @expires_at} ago" }
    elsif @soon
      Badge(:accent) { @brief ? "Soon" : (@expires_at.to_date == Date.current ? "Expires today" : "Expires in #{time_ago_in_words @expires_at}") }
    elsif !@brief
      span(class: "text-sm text-base-content/60") { "Expires #{@expires_at.to_date.to_fs(:long)}" }
    end
  end
end
