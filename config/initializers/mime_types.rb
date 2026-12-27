# Be sure to restart your server when you modify this file.

# Add new mime types for use in respond_to blocks:
# Mime::Type.register "text/richtext", :rtf

# OpenGraph+ uses this format for rendering pages as social card images
# (`skip_lookup` keeps `Accept: text/html` meaning HTML, which is what Turbo sends).
Mime::Type.register "text/html", :opengraph, [], [], true
