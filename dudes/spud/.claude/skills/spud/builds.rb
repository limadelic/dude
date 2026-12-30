Encoding.default_external = Encoding::UTF_8

require "json"
require "open3"
require "shellwords"

class Call
  def initialize(limit) = @limit = limit

  def run(*cmd)
    Open3.popen3(*cmd, pgroup: true) do |stdin, out, err, wait|
      stdin.close
      readers = [out, err].map { |io| Thread.new { io.read } }
      status = wait.join(@limit) && wait.value
      unless status
        Process.kill("KILL", -wait.pid) rescue nil
        wait.join
      end
      [readers[0].value, readers[1].value, status]
    end
  end
end

class List
  def initialize(path) = @path = path

  def rows
    return [] unless File.size?(@path)
    File.open(@path) do |f|
      f.flock(File::LOCK_EX)
      Builds.parse(f.read)
    end
  end

  def add(repo, sha, fixer, shipper, now)
    edit { |rows| Builds.with(rows, [repo, sha, fixer, shipper, now.to_s]) }
  end

  def off(row)
    edit { |rows| rows - [row] }
  end

  def edit
    File.open(@path, File::RDWR | File::CREAT) do |f|
      f.flock(File::LOCK_EX)
      rows = Builds.parse(f.read)
      f.rewind
      f.truncate(0)
      f.write(Builds.dump(yield(rows)))
    end
  end
end

module Builds
  LIMIT = 120
  CALL = Call.new(LIMIT)

  module_function

  def run(argv)
    list, command, *args = argv
    if command == "add" && args.size.between?(3, 4)
      List.new(list).add(args[0], args[1], args[2], args[3].to_s, Time.now.to_i)
    elsif command == "check" && args.empty?
      File.open(__FILE__) do |script|
        check(List.new(list), Time.now.to_i) if script.flock(File::LOCK_EX | File::LOCK_NB)
      end
    else
      abort "usage: builds.rb LIST add REPO SHA FIXER [SHIPPER] | builds.rb LIST check"
    end
  end

  def parse(text) = text.lines.map { |line| line.chomp.split("\t", -1) }.reject(&:empty?)

  def dump(rows) = rows.map { |row| row.join("\t") + "\n" }.join

  def with(rows, row) = rows.reject { |r| r[0] == row[0] && r[1] == row[1] } + [row]

  def check(list, now)
    list.rows.each { |row| list.off(row) if handle(row, now) }
  end

  def handle(row, now)
    repo, sha, fixer, shipper, epoch = row
    state, text = (verdict(repo, sha) rescue [:open])
    line = "#{bare(repo)} #{sha[0, 8]}"
    case state
    when :open
      return false unless now - epoch.to_i > 3600
      notify(fixer, "#{line} no result after 60 min")
    when :red then notify(fixer, "#{line} #{text}")
    when :green, :cancelled then shipper.empty? || notify(shipper, "#{line} #{text}")
    end
  end

  def verdict(repo, sha)
    runs = fetch_runs(repo, sha)
    return [:open] if runs.empty?
    return [:open] if remote?(repo) && runs.any? { |run| run["status"] != "completed" }
    failed = failed_run(repo, runs)
    return red_text(repo, failed) if failed
    return [:open] if runs.any? { |run| run["status"] != "completed" }
    return [:cancelled, "CANCELLED"] if runs.any? { |run| run["conclusion"] == "cancelled" }
    green(repo, runs)
  end

  def fetch_runs(repo, sha)
    full = sha.size == 40 ? sha : gh(repo, "api", "repos/#{bare(repo)}/commits/#{sha}", "--jq", ".sha").strip
    JSON.parse(gh(repo, "api", "repos/#{bare(repo)}/actions/runs?head_sha=#{full}&per_page=100", "--jq", "[.workflow_runs[] | {id, name, status, conclusion}]"))
  end

  def failed_run(repo, runs)
    runs.each do |run|
      next unless bad?(run["conclusion"])
      run = run.merge("jobs" => jobs(repo, run["id"]))
      return run if red?(run)
    end
    nil
  end

  def jobs(repo, id)
    JSON.parse(gh(repo, "run", "view", id.to_s, "-R", bare(repo), "--json", "jobs"))["jobs"]
  end

  def red_text(repo, run)
    job = run["jobs"].find { |j| bad?(j["conclusion"]) && !quarantined?(j["name"]) }
    name = job ? job["name"] : run["name"]
    log = failed_log(repo, run["id"]).each_line.reject { |line| quarantined?(line.split("\t", 2).first) }.join
    error = first_error(log)
    [:red, error.empty? ? "RED: #{name}" : "RED: #{name}: #{error}"]
  end

  def green(repo, runs)
    return [:green, "GREEN"] if remote?(repo)
    runs = newest(runs).map { |run| run.merge("jobs" => jobs(repo, run["id"])) }
    text = runs.map { |run| plain(gh(repo, "run", "view", run["id"].to_s, "-R", bare(repo), "--log")) }.join
    lint_text = text.each_line.select { |line| line.split("\t", 2).first.to_s.include?("lint") }.join
    found = offenses(lint_text)
    lint = total(lint_text, /inspected, (no|\d+) offenses? detected/)
    n = lint || found.size
    return [:red, lint_red(n, found)] if n > 0
    lint_job = runs.any? { |run| run["jobs"].any? { |job| job["name"].include?("lint") } }
    [:green, counts(text, lint, lint_job)]
  end

  def newest(runs) = runs.group_by { |run| run["name"] }.values.map { |same| same.max_by { |run| run["id"].to_i } }

  def lint_red(n, found)
    tail = found.empty? ? "" : ": #{found.first.join(" ")}"
    "RED: lint: #{n} #{n == 1 ? "offense" : "offenses"}#{tail}"
  end

  def gh(repo, *args)
    cmd = ["gh", *args]
    out, err, status = if remote?(repo)
      CALL.run("zsh", "-lic", '"$0" "$@"', engine(repo), Shellwords.join(cmd))
    else
      CALL.run(*cmd)
    end
    raise err.strip.lines.first.to_s.strip unless status&.success?
    out
  end

  def failed_log(repo, id)
    gh(repo, "run", "view", id.to_s, "-R", bare(repo), "--log-failed")
  rescue StandardError
    ""
  end

  def notify(name, line)
    case deliver(name, line)
    when :sent then true
    when :off then deliver("dude", "#{name} is off: #{line}") == :sent
    else false
    end
  end

  def deliver(name, line)
    out, err, status = CALL.run("dude", *name.split(" "), line)
    return :off if (out + err).include?("is off")
    status&.success? ? :sent : :failed
  end

  def remote?(repo) = repo.match?(/\A\w+:/)

  def engine(repo) = repo[/\A(\w+):/, 1]

  def bare(repo) = repo.sub(/\A\w+:/, "")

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
