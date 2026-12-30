// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
// Tells the native app shell when Turbo changes the page. Does nothing in a browser.
import "hyperkit/turbo-rails"
// Keeps the native apps' sidebar pane lit for the container in view. Does nothing in a browser.
import { followRows } from "hyperkit/panes"
followRows({ rows: "a[data-sidebar-row]" })
import "native"
import "controllers"

import LocalTime from "local-time"
LocalTime.start()
document.addEventListener("turbo:morph", () => {
  LocalTime.run()
})
