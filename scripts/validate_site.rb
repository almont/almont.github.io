#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"
require "rexml/document"

ROOT = File.expand_path("..", __dir__)

def read(path)
  File.read(File.join(ROOT, path))
end

def size(path)
  File.size(File.join(ROOT, path))
end

def assert(condition, message)
  raise message unless condition
end

html = read("index.html")

assert(size("index.html") < 50_000, "index.html should stay lightweight")
assert(html.include?("#1e3a8a"), "professional dark blue accent should be used")
assert(html.include?("#172554"), "strong dark blue accent should be used")
["#0f766e", "#134e4a", "#d97706"].each do |retired_color|
  assert(!html.include?(retired_color), "#{retired_color} should not be used in the professional palette")
end
assert(!html.include?("fonts.googleapis.com"), "Google Fonts CSS should not be loaded")
assert(!html.include?("fonts.gstatic.com"), "Google Fonts preconnect should not be loaded")
assert(!html.match?(/<script\b/i), "page should not include script tags")

csp_match = html.match(/http-equiv="Content-Security-Policy"\s+content="([^"]+)"/)
assert(csp_match, "Content-Security-Policy meta tag is required")
csp = csp_match[1]
["default-src 'self'", "script-src 'none'", "object-src 'none'", "base-uri 'none'", "form-action 'none'"].each do |directive|
  assert(csp.include?(directive), "CSP should include #{directive}")
end

assert(html.include?('src="profile-avatar.jpg"'), "JPEG avatar fallback is required")
assert(html.include?("profile-social.jpg"), "social preview image should be optimized")
assert(html.include?("profile-icon.png"), "touch icon should be optimized")
assert(html.include?('width="212"'), "avatar width should be explicit")
assert(html.include?('height="212"'), "avatar height should be explicit")
assert(html.include?('decoding="async"'), "avatar should decode asynchronously")
assert(html.include?('<ul class="role"'), "professional focus chips should be a semantic list")
assert(!html.include?('<p class="role"'), "professional focus chips should not be a paragraph")
assert(html.include?('<section class="focus" aria-labelledby="focus-title">'), "focus area should be a labelled section")
assert(html.include?('<h2 id="focus-title" class="sr-only">What I do</h2>'), "focus section should have a heading")
assert(html.scan(/<article class="focus-item">/).size == 3, "focus cards should remain articles")
assert(html.scan(/<h3>/).size == 3, "each focus article should have a heading")
["Based in Brazil, working with global teams.", "Let’s connect", "View GitHub", "Selected impact", "opens in a new tab"].each do |removed_text|
  assert(!html.include?(removed_text), "#{removed_text} should not be rendered")
end
["availability", "cta-row", "button-link", "impact-title"].each do |removed_class_or_id|
  assert(!html.include?(removed_class_or_id), "#{removed_class_or_id} should be removed")
end
assert(html.include?("outline: 3px solid"), "focus-visible styles should include an explicit outline")
assert(html.include?('focusable="false"'), "decorative SVG icons should not be keyboard focusable")
assert(html.include?("width: 22px;"), "link icons should be slightly larger")
assert(html.include?("height: 22px;"), "link icons should be slightly larger")

assert(File.exist?(File.join(ROOT, "profile-avatar.jpg")), "profile-avatar.jpg is required")
assert(File.exist?(File.join(ROOT, "profile-social.jpg")), "profile-social.jpg is required")
assert(File.exist?(File.join(ROOT, "profile-icon.png")), "profile-icon.png is required")
assert(size("profile-avatar.jpg") < 250_000, "profile-avatar.jpg should be under 250 KB")
assert(size("profile-social.jpg") < 300_000, "profile-social.jpg should be under 300 KB")
assert(size("profile-icon.png") < 80_000, "profile-icon.png should be under 80 KB")

manifest = JSON.parse(read("manifest.json"))
manifest_icons = manifest.fetch("icons").map { |icon| icon.fetch("src") }
assert(manifest_icons.include?("profile-icon.png"), "manifest should use optimized profile icon")
assert(!manifest_icons.include?("profile.png"), "manifest should not use the large source profile image")
REXML::Document.new(read("sitemap.xml"))

puts "site validation ok"
