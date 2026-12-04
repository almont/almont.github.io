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
expected_summary = [
  "I’m an engineering leader with 20+ years in software and 10+ years leading teams, projects, and building scalable platforms.",
  "I combine strong people leadership and project execution with sharp technical judgment across architecture, reliability, scalability.",
  "My focus is creating clarity, ownership, and sustainable delivery rhythms so teams can grow, execute with confidence, and build systems aligned with real business outcomes."
]
expected_focus_items = {
  "Lead teams with clarity" => "Grow people, ownership, and execution discipline across cross-functional teams.",
  "Deliver complex platforms" => "Lead scalable systems across fintech, energy, e-commerce, IoT, CRM, and digital products.",
  "Scale engineering quality" => "Strengthen architecture, reliability, DevEx, documentation, and sustainable delivery practices."
}
expected_meta_description = "Engineering leader with 20+ years in software, 10+ years leading teams, and deep focus on scalable platforms, reliability, and business outcomes."

assert(size("index.html") < 50_000, "index.html should stay lightweight")
assert(html.include?("#14532d"), "dark green accent should be used")
assert(html.include?("#052e16"), "strong dark green accent should be used")
["#1e3a8a", "#172554", "#0f766e", "#134e4a", "#d97706"].each do |retired_color|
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
expected_summary.each do |summary_text|
  assert(html.include?(summary_text), "approved profile summary should include: #{summary_text}")
end
expected_focus_items.each do |heading, body|
  assert(html.include?("<h3>#{heading}</h3>"), "focus cards should include heading: #{heading}")
  assert(html.include?("<p>#{body}</p>"), "focus cards should include body: #{body}")
end
assert(html.include?(expected_meta_description), "meta descriptions should use the approved profile positioning")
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
assert(manifest.fetch("description") == expected_meta_description, "manifest description should use the approved profile positioning")
assert(manifest_icons.include?("profile-icon.png"), "manifest should use optimized profile icon")
assert(!manifest_icons.include?("profile.png"), "manifest should not use the large source profile image")
assert(readme.include?("ruby scripts/validate_site.rb"), "README should document the validation command")
assert(readme.include?("ruby -run -e httpd . -p 8000"), "README should document the local preview command")
assert(readme.include?("http://localhost:8000"), "README should document the local preview URL")
REXML::Document.new(read("sitemap.xml"))

puts "site validation ok"
