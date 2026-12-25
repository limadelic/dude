require 'open3'

BASE = 'origin/main'.freeze
HOME = File.expand_path('../../..', __dir__)
LIST = File.join(HOME, 'private.local.md')

def git(repo, *args)
  out, status = Open3.capture2('git', '-C', repo, *args)
  abort "git #{args.first} failed" unless status.success?
  out.force_encoding('UTF-8').scrub
end

def hits(lines, words)
  lines.filter_map do |place, text|
    word = words.find { |entry| text.downcase.include?(entry) }
    "#{place}: #{word}" if word
  end
end

def added(diff)
  file = nil
  row = 0
  diff.lines.each_with_object([]) do |line, found|
    case line
    when /\A\+\+\+ (?:b\/)?(.*)/ then file = Regexp.last_match(1)
    when /\A@@ -\S+ \+(\d+)/ then row = Regexp.last_match(1).to_i
    when /\A\+(.*)/
      found << ["#{file}:#{row}", Regexp.last_match(1)]
      row += 1
    end
  end
end

abort 'usage: ruby prcheck.rb REPO SHA [BODY_FILE]' if ARGV.size < 2
repo, sha, body = ARGV
abort "no list at #{LIST}" unless File.file?(LIST)
tracked = system('git', '-C', HOME, 'ls-files', '--error-unmatch', LIST, out: File::NULL, err: File::NULL)
abort 'the list is tracked by git' if tracked

words = File.readlines(LIST, chomp: true).map { |word| word.strip.downcase }.reject(&:empty?)
abort 'the list is empty' if words.empty?

range = "#{BASE}...#{sha}"
names = git(repo, 'diff', '--name-only', '--diff-filter=d', range).lines(chomp: true)
log = git(repo, 'log', '--format=%h %s %b', "#{BASE}..#{sha}").lines(chomp: true)
found = hits(added(git(repo, 'diff', '-U0', range)), words)
found += hits(names.map { |name| ['file name', name] }, words)
found += hits(log.map { |line| ["message #{line[0, 8]}", line] }, words)
found += hits(File.readlines(body).each_with_index.map { |line, at| ["body:#{at + 1}", line] }, words) if body

puts found.empty? ? 'clean' : found
exit(found.empty? ? 0 : 1)
