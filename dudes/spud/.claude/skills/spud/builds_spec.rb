require "rr"
require "json"
require_relative "builds"

RSpec.configure { |c| c.mock_with :rr; c.include RR::DSL }

module Spec
  ExitStatus = Struct.new(:ok) { def success? = ok }
  Scene = Struct.new(:sent, :offs, :calls)

  RSpec.describe Builds do
    let(:repo) { "limadelic/dude" }
    let(:remote) { "mule:acme/shop" }
    let(:sha) { "b6e70121" }
    let(:line) { "#{repo} #{sha}" }
    let(:row) { [repo, sha, "dude A", "dude B", "10000"] }
    let(:alone) { [repo, sha, "dude A", "", "10000"] }
    let(:red) { [ci("1", "failure", jobs: [job("specs", "failure")])] }
    let(:green) { [ci("1", "success")] }
    let(:ok) { ExitStatus.new(true) }
    let(:bad) { ExitStatus.new(false) }

    def ci(id, conclusion, jobs: [], name: "ci")
      { id: id, name: name, status: conclusion.to_s.empty? ? "in_progress" : "completed", conclusion: conclusion, jobs: jobs }
    end

    def job(name, conclusion)
      { name: name, conclusion: conclusion }
    end

    def answer_gh(args, runs, log, logs)
      text = args.join(" ")
      return "FULL\n" if text.include?("commits")
      return JSON.generate(runs.map { |r| r.slice(:id, :name, :status, :conclusion) }) if text.include?("actions/runs")
      return JSON.generate({ jobs: runs.find { |r| r[:id] == args[3] }[:jobs] }) if text.include?("--json")
      return logs.fetch(args[3], log) if args.include?("--log")
      log
    end

    def scene(rows: [row], runs: [], log: "", logs: {}, answer: true, now: 10_000, down: nil, off: [])
      list = Object.new
      sent = []
      offs = []
      calls = []
      stub(list).rows { rows }
      stub(list).off { |r| offs << r }
      stub(Builds).gh do |*args|
        calls << args
        raise "gh down" if down && args.join(" ").include?(down)
        answer_gh(args, runs, log, logs)
      end
      stub(Builds).deliver { |name, text| sent << [name, text]; off.include?(name) ? :off : answer ? :sent : :failed }
      Builds.check(list, now)
      Scene.new(sent, offs, calls)
    end

    describe "rows" do
      it("reads back what it writes") { expect(Builds.parse(Builds.dump([row]))).to eq [row] }
      it("drops empty lines") { expect(Builds.parse("\n")).to eq [] }
      it("adds a row") { expect(Builds.with([], row)).to eq [row] }
      it("keeps one row per repo and sha") { expect(Builds.with([row], [repo, sha, "dude C", "", "10005"])).to eq [[repo, sha, "dude C", "", "10005"]] }
    end

    describe "run" do
      it("aborts with usage on a bad command") { expect { Builds.run(["l", "nope"]) }.to raise_error(SystemExit) }
    end

    describe "check" do
      it("does not call gh with no rows") { expect(scene(rows: []).calls).to eq [] }
      it("stays with no run for less than 60 min") { expect(scene(runs: []).offs).to eq [] }
      it("says no result after 60 min and leaves") { expect(scene(runs: [], now: 13_601).sent).to eq [["dude A", "#{line} no result after 60 min"]] }
      it("keeps it when the line does not arrive") { expect(scene(runs: [], now: 13_601, answer: false).offs).to eq [] }
      it("says no result after 60 min when gh keeps failing") { expect(scene(down: "api", now: 13_601).sent).to eq [["dude A", "#{line} no result after 60 min"]] }
      it("stays when gh fails") { expect(scene(down: "api").offs).to eq [] }
      it("stays while a run is not completed") { expect(scene(runs: [ci("1", "")]).offs).to eq [] }
      it("sends RED to the fixer only") { expect(scene(runs: red).sent).to eq [["dude A", "#{line} RED: specs"]] }
      it("leaves RED when it arrived") { expect(scene(runs: red).offs).to eq [row] }
      it("keeps RED when the fixer does not answer") { expect(scene(runs: red, answer: false).offs).to eq [] }
      it("says the job when the failed log cannot be read") { expect(scene(runs: red, down: "--log-failed").sent).to eq [["dude A", "#{line} RED: specs"]] }
      it("calls RED even when another run is not completed") { expect(scene(runs: [ci("1", ""), ci("2", "failure", jobs: [job("specs", "failure")])]).sent).to eq [["dude A", "#{line} RED: specs"]] }
      it("sends RED lint with the first offense") { expect(scene(runs: green, log: "lint\tstep\tapp/x.rb:3:1: C: Style/Foo: bad\n").sent).to eq [["dude A", "#{line} RED: lint: 1 offense: app/x.rb:3 Style/Foo"]] }
      it("counts only the newest run of a workflow name") { expect(scene(runs: [ci("9", "success"), ci("10", "success")], logs: { "9" => "5 examples, 0 failures\n", "10" => "10 examples, 0 failures\n" }).sent).to eq [["dude B", "#{line} GREEN: 10 specs"]] }
      it("adds the counts of runs with different workflow names") { expect(scene(runs: [ci("9", "success"), ci("10", "success", name: "docs")], logs: { "9" => "2 examples, 0 failures\n", "10" => "3 examples, 0 failures\n" }).sent).to eq [["dude B", "#{line} GREEN: 5 specs"]] }
      it("keeps a red of an older run of the same workflow") { expect(scene(runs: [ci("9", "failure", jobs: [job("specs", "failure")]), ci("10", "success")]).sent).to eq [["dude A", "#{line} RED: specs"]] }
      it("sends GREEN with the counts to the shipper") { expect(scene(runs: green, log: "2230 examples, 0 failures\n238 scenarios (238 passed)\n").sent).to eq [["dude B", "#{line} GREEN: 2230 specs, 238 scenarios"]] }
      it("leaves GREEN when it arrived") { expect(scene(runs: green).offs).to eq [row] }
      it("sends CANCELLED to the shipper") { expect(scene(runs: [ci("1", "cancelled")]).sent).to eq [["dude B", "#{line} CANCELLED"]] }
      it("says a fixer that is off to dude and leaves when that arrives") { expect(scene(runs: red, off: ["dude A"]).sent).to eq [["dude A", "#{line} RED: specs"], ["dude", "dude A is off: #{line} RED: specs"]] }
      it("keeps the row when the fixer is off and dude is off too") { expect(scene(runs: red, off: ["dude A", "dude"]).offs).to eq [] }
      it("does not tell dude when the fixer fails for another reason") { expect(scene(runs: red, answer: false).sent.map(&:first)).to eq ["dude A"] }
      it("says a shipper that is off to dude and leaves when that arrives") { expect(scene(runs: green, off: ["dude B"]).offs).to eq [row] }
      it("tells dude the shipper is off") { expect(scene(runs: green, off: ["dude B"]).sent.last).to eq ["dude", "dude B is off: #{line} GREEN"] }
      it("leaves a green build with no shipper silently") { expect(scene(rows: [alone], runs: green).sent).to eq [] }
      it("leaves a green build with no shipper") { expect(scene(rows: [alone], runs: green).offs).to eq [alone] }
      it("sends a run whose only bad job is quarantined as GREEN") { expect(scene(runs: [ci("1", "failure", jobs: [job("Quarantined specs", "failure")])], log: "2230 examples, 0 failures\n").sent).to eq [["dude B", "#{line} GREEN: 2230 specs"]] }
      it("names the real bad job beside a quarantined one") { expect(scene(runs: [ci("1", "failure", jobs: [job("Quarantined x", "failure"), job("specs", "failure")])], log: "Quarantined x\tstep\t2026-01-01T00:00:00Z rspec ./a_spec.rb:1 # bad\nspecs\tstep\t2026-01-01T00:00:00Z rspec ./b_spec.rb:2 # real\n").sent).to eq [["dude A", "#{line} RED: specs: rspec ./b_spec.rb:2 # real"]] }
      it("lists all runs of a commit in one call") { expect(scene(runs: [ci("1", "success"), ci("2", "success")]).calls.count { |c| c.join(" ").include?("actions/runs") }).to eq 1 }
      it("reads jobs only for a bad run") { expect(scene(runs: [ci("1", "success"), ci("2", "failure", jobs: [job("specs", "failure")])]).calls.count { |c| c.join(" ").include?("--json") }).to eq 1 }
      it("expands a short sha") { expect(scene(runs: green).calls.any? { |c| c.join(" ").include?("commits") }).to eq true }
      it("does not expand a full sha") { expect(scene(rows: [[repo, "a" * 40, "dude A", "", "10000"]], runs: green).calls.any? { |c| c.join(" ").include?("commits") }).to eq false }
      it("waits for the other runs when a prefixed row goes red early") { expect(scene(rows: [[remote, sha, "dude A", "", "10000"]], runs: [ci("1", "failure", jobs: [job("specs", "failure")]), ci("2", "")]).sent).to eq [] }
      it("sends RED for a prefixed row once the other runs are done") { expect(scene(rows: [[remote, sha, "dude A", "", "10000"]], runs: [ci("1", "failure", jobs: [job("specs", "failure")]), ci("2", "success")]).sent).to eq [["dude A", "acme/shop #{sha} RED: specs"]] }
      it("sends the prefixed repo without its prefix") { expect(scene(rows: [[remote, sha, "dude A", "", "10000"]], runs: red).sent).to eq [["dude A", "acme/shop #{sha} RED: specs"]] }
      it("asks the prefixed repo by its bare name") { expect(scene(rows: [[remote, sha, "dude A", "", "10000"]], runs: red).calls.any? { |c| c.include?("repos/acme/shop/actions/runs?head_sha=FULL&per_page=100") }).to eq true }
      it("sends GREEN for a prefixed repo with no log") { expect(scene(rows: [[remote, sha, "dude A", "dude B", "10000"]], runs: green).sent).to eq [["dude B", "acme/shop #{sha} GREEN"]] }
      it("reads no log for a prefixed green") { expect(scene(rows: [[remote, sha, "dude A", "dude B", "10000"]], runs: green).calls.any? { |c| c.include?("--log") }).to eq false }
    end

    describe "deliver" do
      it("sends to the dude named with spaces and the circled fork") { mock(Builds::CALL).run("dude", "dude", "⑂", "spud", "line") { ["", "", ok] }; expect(Builds.deliver("dude ⑂ spud", "line")).to eq :sent }
      it("reports the dude off") { stub(Builds::CALL).run { ["dude is off", "", ok] }; expect(Builds.deliver("dude A", "line")).to eq :off }
      it("reports a failed delivery when the exit is not 0") { stub(Builds::CALL).run { ["", "", bad] }; expect(Builds.deliver("dude A", "line")).to eq :failed }
      it("reports a failed delivery when the call ran out") { stub(Builds::CALL).run { ["", "", nil] }; expect(Builds.deliver("dude A", "line")).to eq :failed }
    end

    describe "gh" do
      it("runs gh here for a local repo") { mock(Builds::CALL).run("gh", "api", "repos/limadelic/dude") { ["out", "", ok] }; expect(Builds.gh(repo, "api", "repos/limadelic/dude")).to eq "out" }
      it("runs gh through the engine named by the prefix") { mock(Builds::CALL).run("zsh", "-lic", '"$0" "$@"', "mule", "gh api repos/acme/shop/commits/b6e70121") { ["FULL\n", "", ok] }; expect(Builds.gh(remote, "api", "repos/acme/shop/commits/b6e70121")).to eq "FULL\n" }
      it("raises the first line of the error when gh fails") { stub(Builds::CALL).run { ["", "boom\nmore\n", bad] }; expect { Builds.gh(repo, "api") }.to raise_error(RuntimeError, "boom") }
      it("raises when the call ran out") { stub(Builds::CALL).run { ["", "", nil] }; expect { Builds.gh(repo, "api") }.to raise_error(RuntimeError) }
    end
  end
end
