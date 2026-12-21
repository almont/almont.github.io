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
readme = File.exist?(File.join(ROOT, "README.md")) ? read("README.md") : ""
palette = %w[#ffffff #111111 #2563eb #d7ff00 #ff2fa3 #f2f2f2]
expected_summary = [
  "20+ years in software. 10+ years leading teams. Still close to the code.",
  "I run engineering and product as one job. Today that means a team of Forward Deployed Engineers removing manual work.",
  "Teams get clarity and ownership. The business gets outcomes. Nobody gets a 40-slide deck."
]
expected_focus_items = {
  "Lead teams" => "Clear goals. Real ownership. Fewer status meetings.",
  "Ship platforms" => "Payments, e-commerce, IoT, design systems. Built to survive production, not the demo.",
  "Deploy forward" => "Engineers sit with the people who have the problem. Then the problem goes away."
}
expected_roles = ["Engineering Management", "Product Leadership", "Forward Deployed Engineering"]
expected_meta_description = "Engineering manager and product leader. 20+ years in software, 10+ leading teams. Forward Deployed Engineering, platforms, outcomes."
expected_title = "Andre Castro | Engineering Manager"

assert(size("index.html") < 50_000, "index.html should stay lightweight")

# Keycap palette: only the six approved colours.
palette.each do |color|
  assert(html.downcase.include?(color), "palette colour #{color} should be used")
end
html.scan(/#[0-9a-fA-F]{3,8}\b/).map(&:downcase).uniq.each do |color|
  assert(palette.include?(color), "#{color} is not in the keycap palette")
end
assert(!html.match?(/rgba?\(|hsla?\(/), "colours should be palette hex values, not rgb/hsl")
assert(!html.match?(/(linear|radial|conic)-gradient/), "gradients should not be used")
html.scan(/box-shadow:\s*([^;]+);/).flatten.each do |shadow|
  assert(shadow.strip == "none" || shadow.match?(/\A0 \d+px 0 /), "box-shadow should be hard, downward and blur-free: #{shadow}")
end

# Typography from Google Fonts.
assert(html.include?("https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;700&family=Space+Mono:wght@400;700&display=swap"), "Space Grotesk and Space Mono should load from Google Fonts")
assert(!html.downcase.include?("manrope"), "Manrope should be removed")
assert(!html.match?(/<script\b/i), "page should not include script tags")
assert(!html.match?(/<form\b|<input\b/i), "page should not include forms or inputs")

csp_match = html.match(/http-equiv="Content-Security-Policy"\s+content="([^"]+)"/)
assert(csp_match, "Content-Security-Policy meta tag is required")
csp = csp_match[1]
["default-src 'self'", "script-src 'none'", "object-src 'none'", "base-uri 'none'", "form-action 'none'",
 "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com", "font-src https://fonts.gstatic.com"].each do |directive|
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
expected_roles.each do |role|
  assert(html.include?("<li>#{role}</li>"), "role band should include: #{role}")
end
assert(html.include?('<section class="focus" id="work" aria-labelledby="focus-title">'), "focus area should be a labelled section")
assert(html.include?('<h2 id="focus-title">Lead. Ship. Fix.</h2>'), "focus section should have a visible heading")
assert(html.scan(/<article class="focus-item">/).size == 3, "focus cards should remain articles")
assert(html.scan(/<h3>/).size == 3, "each focus article should have a heading")
expected_summary.each do |summary_text|
  assert(html.include?(summary_text), "approved profile summary should include: #{summary_text}")
end
expected_focus_items.each do |heading, body|
  assert(html.include?("<h3>#{heading}</h3>"), "focus cards should include heading: #{heading}")
  assert(html.include?("<p>#{body}</p>"), "focus cards should include body: #{body}")
end
assert(html.include?(expected_meta_description), "meta descriptions should use the approved profile positioning")
assert(html.include?("<title>#{expected_title}</title>"), "title should use the approved positioning")

# Copy that should not appear.
["Based in Brazil, working with global teams.", "Let’s connect", "View GitHub", "Selected impact", "opens in a new tab", "Lemon"].each do |removed_text|
  assert(!html.include?(removed_text), "#{removed_text} should not be rendered")
end
["availability", "cta-row", "button-link", "impact-title"].each do |removed_class_or_id|
  assert(!html.include?(removed_class_or_id), "#{removed_class_or_id} should be removed")
end
visible_html = html.sub(%r{<style>.*?</style>}m, "").gsub(/https?:\/\/[^"\s]+/, "")
assert(!visible_html.match?(/[\w.+-]+@[\w-]+\.[a-z]{2,}/i), "page should not expose an e-mail address")
assert(!html.include?("+55"), "page should not expose a phone number")

assert(html.include?("outline: 3px solid"), "focus-visible styles should include an explicit outline")
assert(html.include?("min-height: 44px"), "interactive elements should have 44px touch targets")
assert(html.include?('focusable="false"'), "decorative SVG icons should not be keyboard focusable")
assert(html.include?("width: 22px;"), "link icons should be slightly larger")
assert(html.include?("height: 22px;"), "link icons should be slightly larger")
assert(html.include?('href="https://www.linkedin.com/in/almont/"'), "LinkedIn link should point to the canonical profile URL")
assert(!html.include?("andreluizmonteiro"), "old LinkedIn profile URL should not be used")
assert(html.include?('href="https://github.com/almont"'), "GitHub link should point to the profile URL")
assert(!html.include?("github.com/almont?tab=repositories"), "GitHub link should not include repository tab parameters")

assert(File.exist?(File.join(ROOT, "profile-avatar.jpg")), "profile-avatar.jpg is required")
assert(File.exist?(File.join(ROOT, "profile-social.jpg")), "profile-social.jpg is required")
assert(File.exist?(File.join(ROOT, "profile-icon.png")), "profile-icon.png is required")
assert(size("profile-avatar.jpg") < 250_000, "profile-avatar.jpg should be under 250 KB")
assert(size("profile-social.jpg") < 300_000, "profile-social.jpg should be under 300 KB")
assert(size("profile-icon.png") < 80_000, "profile-icon.png should be under 80 KB")

manifest = JSON.parse(read("manifest.json"))
manifest_icons = manifest.fetch("icons").map { |icon| icon.fetch("src") }
assert(manifest.fetch("name") == expected_title, "manifest name should use the approved positioning")
assert(manifest.fetch("description") == expected_meta_description, "manifest description should use the approved profile positioning")
assert(manifest_icons.include?("profile-icon.png"), "manifest should use optimized profile icon")
assert(!manifest_icons.include?("profile.png"), "manifest should not use the large source profile image")
assert(readme.include?("ruby scripts/validate_site.rb"), "README should document the validation command")
assert(readme.include?("ruby -run -e httpd . -p 8000"), "README should document the local preview command")
assert(readme.include?("http://localhost:8000"), "README should document the local preview URL")
REXML::Document.new(read("sitemap.xml"))

puts "site validation ok"
