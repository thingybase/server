// What the native apps add to a page: a label printer and a camera that reads QR codes.
// A browser has neither, so there Print opens the PDF and there's no Scan button.

import { press } from "hyperkit/navigation"

const printer = () => window.thingybasePrinter
const scanner = () => window.thingybaseScanner

const print = link =>
  printer().print(link.href, { tape: link.dataset.labelTape }).then(({ status, reason }) => {
    if (status === "failed") alert(reason)
  })

const scan = () =>
  scanner().scan().then(({ status, text, reason }) => {
    if (status === "failed") return alert(reason)
    if (status !== "scanned") return
    const path = URL.parse(text)?.pathname
    path?.startsWith("/labels/") ? press("push", path) : alert("That isn't a Thingybase label.")
  })

// A link to a label's PDF says how wide its tape is. The app prints it on the label printer.
// A link that scans is only in the page where there's a camera.
window.addEventListener("click", event => {
  const link = event.target.closest?.("a[data-label-tape], a[data-scan]")
  const scans = link?.matches("[data-scan]")
  if (!link || !(scans ? scanner() : printer())) return
  event.preventDefault()
  event.stopPropagation()
  scans ? scan() : print(link)
}, true)

// The Scan button waits in a template until there's a camera to scan with.
const offer = () => {
  if (scanner()) document.querySelectorAll("template[data-scan]").forEach(it => it.replaceWith(it.content))
}
addEventListener("turbo:load", offer)
addEventListener("turbo:render", offer)
