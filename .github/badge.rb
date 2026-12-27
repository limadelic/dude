require 'json'
require 'open3'
require 'uri'

START = '<!-- badges-start -->'
STOP = '<!-- badges-end -->'
BLOCK = /#{START}.*?#{STOP}/m
ORDER = %w[cukes specs lint]

def gh(*args, stdin: '')
  out, err, status = Open3.capture3('gh', *args, stdin_data: stdin)
  abort "gh #{args.first} failed: #{err.strip}" unless status.success?

  out
end

def link(badge)
  label = badge.fetch('label')
  image = "https://img.shields.io/static/v1?#{URI.encode_www_form(label: label, message: badge.fetch('message'), color: badge.fetch('color'))}"
  "[![#{label}](#{image})](#{ENV.fetch('RUN_URL')})"
end

pulls = JSON.parse(gh('pr', 'list', '--head', ENV.fetch('BRANCH'), '--state', 'open', '--json', 'number,body,isCrossRepository'))
pr = pulls.find { |pull| !pull['isCrossRepository'] }
exit 0 unless pr

found = Dir.glob(File.join(ENV.fetch('BADGE_DIR'), '**', 'badge.json')).to_h do |file|
  badge = JSON.parse(File.read(file))
  [badge.fetch('label'), badge]
end
badges = ORDER.map { |label| found.fetch(label) { { 'label' => label, 'message' => 'no result', 'color' => 'red' } } }
block = "#{START}\n\n#{badges.map { |badge| link(badge) }.join(' ')}\n\n#{STOP}"
body = pr.fetch('body').to_s
updated = body.match?(BLOCK) ? body.sub(BLOCK) { block } : [block, body].reject(&:empty?).join("\n\n")
gh('pr', 'edit', pr.fetch('number').to_s, '--body-file', '-', stdin: updated) unless updated == body
