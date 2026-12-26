require 'json'
require 'open3'
require 'uri'

START = '<!-- badges-start -->'
STOP = '<!-- badges-end -->'
BLOCK = /#{START}.*?#{STOP}/m

def gh(*args, stdin: '')
  out, err, status = Open3.capture3('gh', *args, stdin_data: stdin)
  abort "gh #{args.first} failed: #{err.strip}" unless status.success?

  out
end

pulls = JSON.parse(gh('pr', 'list', '--head', ENV.fetch('BRANCH'), '--state', 'open', '--json', 'number,body,isCrossRepository'))
pr = pulls.find { |pull| !pull['isCrossRepository'] }
exit 0 unless pr

file = Dir.glob(File.join(ENV.fetch('BADGE_DIR'), '**', 'badge.json')).first
badge = file ? JSON.parse(File.read(file)) : { 'label' => 'cukes', 'message' => 'no result', 'color' => 'red' }
image = "https://img.shields.io/static/v1?#{URI.encode_www_form(label: badge.fetch('label'), message: badge.fetch('message'), color: badge.fetch('color'))}"
block = "#{START}\n\n[![#{badge.fetch('label')}](#{image})](#{ENV.fetch('RUN_URL')})\n\n#{STOP}"
body = pr.fetch('body').to_s
updated = body.match?(BLOCK) ? body.sub(BLOCK) { block } : [block, body].reject(&:empty?).join("\n\n")
gh('pr', 'edit', pr.fetch('number').to_s, '--body-file', '-', stdin: updated) unless updated == body
