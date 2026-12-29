require "json"
require "open3"
require "timeout"

repo, sha, *who = ARGV
abort "usage: watch.rb REPO SHA WHO..." unless repo && sha && who.any?

Process.daemon
DEADLINE = Time.now + 3600

def gh(*args)
  out, err, status = Open3.capture3("gh", *args)
  raise err.strip.lines.first.to_s.strip unless status.success?
  out
end

def plain(text) = text.gsub(/\e\[[\d;]*m/, "")

def ok?(conclusion) = %w[success skipped neutral].include?(conclusion)

def first_error(log)
  lines = plain(log).each_line.filter_map { |line| line.split("\t", 3)[2]&.sub(/\A\S+ /, "")&.strip }
  (lines.grep(/\A(rspec \.\/|cucumber \S+:\d+)/).first || lines.grep(/error/i).first).to_s[0, 200]
end

def failed_log(repo, id)
  gh("run", "view", id, "-R", repo, "--log-failed")
rescue
  ""
end

def run_ids(repo, sha)
  full = gh("api", "repos/#{repo}/commits/#{sha}", "--jq", ".sha").strip
  ids = []
  12.times do
    ids = gh("api", "repos/#{repo}/actions/runs?head_sha=#{full}", "--jq", ".workflow_runs[].id").split
    break unless ids.empty?
    sleep 10
  end
  ids
end

def watch(repo, id)
  pid = spawn("gh", "run", "watch", id, "-R", repo, "--exit-status", "--interval", "30", out: File::NULL, err: File::NULL)
  Timeout.timeout([DEADLINE - Time.now, 0.1].max) { Process.wait(pid) }
  true
rescue Timeout::Error
  Process.kill("KILL", pid)
  Process.wait(pid)
  false
end

def total(text, pattern)
  hits = text.scan(pattern).flatten.map(&:to_i)
  hits.sum unless hits.empty?
end

def offenses(text) = text.scan(/(\S+\.rb:\d+):\d+: [A-Z]: (\S+): /)

def counts(text, lint, lint_job)
  specs = total(text, /(\d+) examples?,/)
  scenarios = total(text, /(\d+) scenarios? \(/)
  parts = []
  parts << "#{specs} specs" if specs
  parts << "#{scenarios} scenarios" if scenarios
  parts << (lint ? "lint #{lint}" : "lint not read") if lint || lint_job
  parts.empty? ? "GREEN" : "GREEN: #{parts.join(", ")}"
end

def verdict(repo, ids)
  return "no run found" if ids.empty?
  ids.each { |id| return "not finished after 60 min: #{id}" unless watch(repo, id) }
  runs = ids.map { |id| [id, JSON.parse(gh("run", "view", id, "-R", repo, "--json", "name,conclusion,jobs"))] }
  raise "conclusion unknown" if runs.any? { |_, r| r["conclusion"].nil? }
  unfinished = runs.find { |_, r| r["conclusion"] == "" }
  return "not finished: #{unfinished[0]}" if unfinished
  id, run = runs.find { |_, r| !ok?(r["conclusion"]) && r["conclusion"] != "cancelled" }
  if run
    job = run["jobs"].find { |j| !ok?(j["conclusion"]) && j["conclusion"] != "cancelled" }
    name = job ? job["name"] : run["name"]
    error = first_error(failed_log(repo, id))
    return error.empty? ? "RED: #{name}" : "RED: #{name}: #{error}"
  end
  return "CANCELLED" if runs.any? { |_, r| r["conclusion"] == "cancelled" }
  text = runs.map { |id, _| plain(gh("run", "view", id, "-R", repo, "--log")) }.join
  lint_text = text.each_line.select { |line| line.split("\t", 2).first.to_s.include?("lint") }.join
  found = offenses(lint_text)
  lint = total(lint_text, /inspected, (no|\d+) offenses? detected/)
  n = lint || found.size
  if n > 0
    tail = found.empty? ? "" : ": #{found.first.join(" ")}"
    return "RED: lint: #{n} #{n == 1 ? "offense" : "offenses"}#{tail}"
  end
  counts(text, lint, runs.any? { |_, r| r["jobs"].any? { |j| j["name"].include?("lint") } })
end

short = sha[0, 8]
text = begin
  verdict(repo, run_ids(repo, sha))
rescue => e
  "gh failed: #{e.message}"
end

def deliver(name, line)
  3.times do
    out, status = Open3.capture2e("dude", *name.split(" "), line)
    return "is off" if out.include?("is off")
    return if status.success?
  end
  "did not answer"
end

line = "#{repo} #{short} #{text}"
missed, reached = who.join(" ").split(",").map { |name| [name, deliver(name, line)] }.partition(&:last)
if reached.any?
  missed.each { |name, why| deliver(reached.first.first, "#{repo} #{short}: #{name} #{why}, the line did not reach them") }
end
