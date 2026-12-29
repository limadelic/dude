Encoding.default_external = Encoding::UTF_8

require "json"
require "open3"

module Builds
  LIMIT = 120

  module_function

  def run(argv)
    list, command, *args = argv
    if command == "add" && args.size.between?(3, 4)
      add(list, *args)
    elsif command == "check" && args.empty?
      check(list)
    else
      abort "usage: builds.rb LIST add REPO SHA FIXER [SHIPPER] | builds.rb LIST check"
    end
  end

  def add(list, repo, sha, fixer, shipper = "", now = Time.now.to_i)
    locked(list, File::RDWR | File::CREAT) do |f|
      rows = rows_of(f).reject { |row| row[0] == repo && row[1] == sha }
      save(f, rows << [repo, sha, fixer, shipper, now.to_s])
    end
  end

  def check(list, now = Time.now.to_i)
    return unless File.size?(list)
    File.open(__FILE__) do |script|
      return unless script.flock(File::LOCK_EX | File::LOCK_NB)
      locked(list) { |f| rows_of(f) }.each do |row|
        locked(list) { |f| save(f, rows_of(f) - [row]) } if handle(row, now)
      end
    end
  end

  def handle(row, now)
    repo, sha, fixer, shipper, epoch = row
    state, text = (verdict(repo, sha) rescue [:open])
    line = "#{repo} #{sha[0, 8]}"
    case state
    when :open
      return false unless now - epoch.to_i > 3600
      deliver(fixer, "#{line} no result after 60 min")
    when :red then deliver(fixer, "#{line} #{text}")
    when :green, :cancelled then shipper.empty? || deliver(shipper, "#{line} #{text}")
    end
  end

  def verdict(repo, sha)
    runs = fetch_runs(repo, sha)
    return [:open] if runs.empty?
    failed = runs.find { |_, run| red?(run) }
    return red_text(repo, *failed) if failed
    return [:open] if runs.any? { |_, run| run["conclusion"].to_s.empty? }
    return [:cancelled, "CANCELLED"] if runs.any? { |_, run| run["conclusion"] == "cancelled" }
    green(repo, runs)
  end

  def fetch_runs(repo, sha)
    full = gh("api", "repos/#{repo}/commits/#{sha}", "--jq", ".sha").strip
    ids = gh("api", "repos/#{repo}/actions/runs?head_sha=#{full}", "--jq", ".workflow_runs[].id").split
    ids.map { |id| [id, JSON.parse(gh("run", "view", id, "-R", repo, "--json", "name,conclusion,jobs"))] }
  end

  def red_text(repo, id, run)
    job = run["jobs"].find { |j| bad?(j["conclusion"]) && !quarantined?(j["name"]) }
    name = job ? job["name"] : run["name"]
    log = failed_log(repo, id).each_line.reject { |line| quarantined?(line.split("\t", 2).first) }.join
    error = first_error(log)
    [:red, error.empty? ? "RED: #{name}" : "RED: #{name}: #{error}"]
  end

  def green(repo, runs)
    text = runs.map { |id, _| plain(gh("run", "view", id, "-R", repo, "--log")) }.join
    lint_text = text.each_line.select { |line| line.split("\t", 2).first.to_s.include?("lint") }.join
    found = offenses(lint_text)
    lint = total(lint_text, /inspected, (no|\d+) offenses? detected/)
    n = lint || found.size
    return [:red, lint_red(n, found)] if n > 0
    lint_job = runs.any? { |_, run| run["jobs"].any? { |job| job["name"].include?("lint") } }
    [:green, counts(text, lint, lint_job)]
  end

  def lint_red(n, found)
    tail = found.empty? ? "" : ": #{found.first.join(" ")}"
    "RED: lint: #{n} #{n == 1 ? "offense" : "offenses"}#{tail}"
  end

  def gh(*args)
    out, err, status = capture("gh", *args)
    raise err.strip.lines.first.to_s.strip unless status&.success?
    out
  end

  def capture(*cmd)
    Open3.popen3(*cmd, pgroup: true) do |stdin, out, err, wait|
      stdin.close
      readers = [out, err].map { |io| Thread.new { io.read } }
      status = wait.join(LIMIT) && wait.value
      unless status
        Process.kill("KILL", -wait.pid) rescue nil
        wait.join
      end
      [readers[0].value, readers[1].value, status]
    end
  end

  def failed_log(repo, id)
    gh("run", "view", id, "-R", repo, "--log-failed")
  rescue StandardError
    ""
  end

  def deliver(name, line)
    out, err, status = capture("dude", *name.split(" "), line)
    !status.nil? && status.success? && !(out + err).include?("is off")
  end

  def locked(list, mode = File::RDWR)
    File.open(list, mode) do |f|
      f.flock(File::LOCK_EX)
      yield f
    end
  end

  def rows_of(f)
    f.rewind
    f.read.lines.map { |line| line.chomp.split("\t", -1) }.reject(&:empty?)
  end

  def save(f, rows)
    f.rewind
    f.truncate(0)
    f.write(rows.map { |row| row.join("\t") + "\n" }.join)
  end

  def plain(text) = text.gsub(/\e\[[\d;]*m/, "")

  def red?(run)
    return bad?(run["conclusion"]) if run["jobs"].empty?
    run["jobs"].any? { |job| bad?(job["conclusion"]) && !quarantined?(job["name"]) }
  end

  def quarantined?(name) = name.to_s.include?("Quarantined")

  def ok?(conclusion) = %w[success skipped neutral].include?(conclusion)

  def bad?(conclusion) = !conclusion.to_s.empty? && !ok?(conclusion) && conclusion != "cancelled"

  def first_error(log)
    lines = plain(log).each_line.filter_map { |line| line.split("\t", 3)[2]&.sub(/\A\S+ /, "")&.strip }
    (lines.grep(/\A(rspec \.\/|cucumber \S+:\d+)/).first || lines.grep(/error/i).first).to_s[0, 200]
  end

  def offenses(text) = text.scan(/(\S+\.rb:\d+):\d+: [A-Z]: (\S+): /)

  def total(text, pattern)
    hits = text.scan(pattern).flatten.map(&:to_i)
    hits.sum unless hits.empty?
  end

  def counts(text, lint, lint_job)
    specs = total(text, /(\d+) examples?,/)
    scenarios = total(text, /(\d+) scenarios? \(/)
    parts = []
    parts << "#{specs} specs" if specs
    parts << "#{scenarios} scenarios" if scenarios
    parts << (lint ? "lint #{lint}" : "lint not read") if lint || lint_job
    parts.empty? ? "GREEN" : "GREEN: #{parts.join(", ")}"
  end
end

if $PROGRAM_NAME == __FILE__
  Builds.run(ARGV)
end
