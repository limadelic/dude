require "rr"
require "tempfile"
require "open3"
require "json"
require_relative "builds"

RSpec.configure { |c| c.mock_with :rr }

SpecStatus = Struct.new(:ok) { def success? = ok }

RSpec.describe Builds do
  let(:tmp) { Tempfile.new("builds") }
  let(:list) { tmp.path }
  let(:sent) { [] }
  let(:answer) { true }
  let(:repo) { "limadelic/dude" }
  let(:sha) { "b6e70121" }
  let(:fixer) { "dude A" }
  let(:shipper) { "dude B" }
  let(:now) { 10_000 }

  after { tmp.close! }

  def rows = File.read(list).lines.map { |line| line.chomp.split("\t", -1) }

  def ci_run(id, conclusion, jobs: [])
    { id: id, name: "ci", conclusion: conclusion, jobs: jobs }
  end

  def gh_with(runs, log: "", raise_on: nil)
    stub(Builds).gh do |*args|
      line = args.join(" ")
      if raise_on && line.include?(raise_on) then raise "gh down"
      elsif line.include?("commits") then "FULL\n"
      elsif line.include?("actions/runs") then runs.map { |r| "#{r[:id]}\n" }.join
      elsif line.include?("--json") then JSON.generate(runs.find { |r| r[:id] == args[2] }.slice(:name, :conclusion, :jobs))
      else log
      end
    end
  end

  describe "add" do
    it "puts one line with the fields" do
      Builds.add(list, repo, sha, fixer, "", now)
      expect(rows).to eq [[repo, sha, fixer, "", now.to_s]]
    end

    it "keeps one line for the same repo and sha" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      Builds.add(list, repo, sha, "dude C", "", now + 5)
      expect(rows).to eq [[repo, sha, "dude C", "", (now + 5).to_s]]
    end
  end

  describe "run" do
    it "adds a build from the command line" do
      Builds.run([list, "add", repo, sha, fixer, shipper])
      expect(rows.first[2..3]).to eq [fixer, shipper]
    end

    it "runs a check from the command line" do
      expect { Builds.run([list, "check"]) }.not_to raise_error
    end

    it "aborts with usage on a bad command" do
      expect { Builds.run([list, "nope"]) }.to raise_error(SystemExit)
    end
  end

  describe "check" do
    before { stub(Builds).deliver { |name, line| sent << [name, line]; answer } }

    it "ends at once when the file is missing" do
      path = list
      tmp.close!
      dont_allow(Builds).gh
      Builds.check(path)
    end

    it "ends at once when the file is empty" do
      dont_allow(Builds).gh
      Builds.check(list)
    end

    it "stays when gh fails" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      stub(Builds).gh { raise "gh down" }
      Builds.check(list, now)
      expect(rows.size).to eq 1
      expect(sent).to eq []
    end

    it "stays with no run for less than 60 min" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([])
      Builds.check(list, now + 3600)
      expect(rows.size).to eq 1
      expect(sent).to eq []
    end

    it "says no result after 60 min to the fixer and leaves" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([])
      Builds.check(list, now + 3601)
      expect(sent).to eq [[fixer, "#{repo} #{sha} no result after 60 min"]]
      expect(rows).to eq []
    end

    it "says no result after 60 min when gh keeps failing" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      stub(Builds).gh { raise "gh down" }
      Builds.check(list, now + 3601)
      expect(sent).to eq [[fixer, "#{repo} #{sha} no result after 60 min"]]
      expect(rows).to eq []
    end

    it "stays when gh fails and the line does not arrive" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      stub(Builds).gh { raise "gh down" }
      stub(Builds).deliver { false }
      Builds.check(list, now + 3601)
      expect(rows.size).to eq 1
    end

    it "sends a run whose only bad job is quarantined as GREEN" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", "failure", jobs: [{ name: "Quarantined specs", conclusion: "failure" }])], log: "2230 examples, 0 failures\n")
      Builds.check(list, now)
      expect(sent).to eq [[shipper, "#{repo} #{sha} GREEN: 2230 specs"]]
    end

    it "names the real bad job beside a quarantined one" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      log = "Quarantined x\tstep\t2026-01-01T00:00:00Z rspec ./a_spec.rb:1 # bad\nspecs\tstep\t2026-01-01T00:00:00Z rspec ./b_spec.rb:2 # real\n"
      gh_with([ci_run("1", "failure", jobs: [{ name: "Quarantined x", conclusion: "failure" }, { name: "specs", conclusion: "failure" }])], log: log)
      Builds.check(list, now)
      expect(sent).to eq [[fixer, "#{repo} #{sha} RED: specs: rspec ./b_spec.rb:2 # real"]]
    end

    it "stays while a run is not completed" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", "")])
      Builds.check(list, now)
      expect(rows.size).to eq 1
      expect(sent).to eq []
    end

    it "sends RED to the fixer only and leaves when it arrived" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", "failure", jobs: [{ name: "specs", conclusion: "failure" }])])
      Builds.check(list, now)
      expect(sent).to eq [[fixer, "#{repo} #{sha} RED: specs"]]
      expect(rows).to eq []
    end

    it "says the job when the failed log cannot be read" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", "failure", jobs: [{ name: "specs", conclusion: "failure" }])], raise_on: "--log-failed")
      Builds.check(list, now)
      expect(sent).to eq [[fixer, "#{repo} #{sha} RED: specs"]]
    end

    it "calls RED even when another run is not completed" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", ""), ci_run("2", "failure", jobs: [{ name: "specs", conclusion: "failure" }])])
      Builds.check(list, now)
      expect(sent).to eq [[fixer, "#{repo} #{sha} RED: specs"]]
    end

    it "sends RED lint with the first offense" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", "success")], log: "lint\tstep\tapp/x.rb:3:1: C: Style/Foo: bad\n")
      Builds.check(list, now)
      expect(sent).to eq [[fixer, "#{repo} #{sha} RED: lint: 1 offense: app/x.rb:3 Style/Foo"]]
    end

    it "sends GREEN with the counts to the shipper and leaves" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", "success")], log: "2230 examples, 0 failures\n238 scenarios (238 passed)\n")
      Builds.check(list, now)
      expect(sent).to eq [[shipper, "#{repo} #{sha} GREEN: 2230 specs, 238 scenarios"]]
      expect(rows).to eq []
    end

    it "sends CANCELLED to the shipper and leaves" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", "cancelled")])
      Builds.check(list, now)
      expect(sent).to eq [[shipper, "#{repo} #{sha} CANCELLED"]]
      expect(rows).to eq []
    end

    it "leaves a green build with no shipper silently" do
      Builds.add(list, repo, sha, fixer, "", now)
      gh_with([ci_run("1", "success")])
      Builds.check(list, now)
      expect(sent).to eq []
      expect(rows).to eq []
    end

    it "keeps the build when the fixer does not answer" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      gh_with([ci_run("1", "failure", jobs: [{ name: "specs", conclusion: "failure" }])])
      stub(Builds).deliver { false }
      Builds.check(list, now)
      expect(rows.size).to eq 1
    end

    it "keeps a build added during a check" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      stub(Builds).gh do |*|
        Builds.add(list, "limadelic/other", "cafe", "dude C", "", now)
        ""
      end
      Builds.check(list, now)
      expect(rows.map(&:first)).to eq [repo, "limadelic/other"]
    end

    it "ends at once while another check holds the script" do
      Builds.add(list, repo, sha, fixer, shipper, now)
      dont_allow(Builds).gh
      File.open(File.expand_path("builds.rb", __dir__)) do |script|
        script.flock(File::LOCK_EX)
        Builds.check(list, now)
      end
      expect(sent).to eq []
    end
  end

  describe "deliver" do
    it "sends to the dude named with spaces and the circled fork" do
      mock(Builds).capture("dude", "dude", "⑂", "spud", "line") { ["", "", SpecStatus.new(true)] }
      expect(Builds.deliver("dude ⑂ spud", "line")).to be true
    end

    it "is not arrived when the dude is off" do
      stub(Builds).capture { ["dude is off", "", SpecStatus.new(true)] }
      expect(Builds.deliver("dude A", "line")).to be false
    end

    it "is not arrived when the exit is not 0" do
      stub(Builds).capture { ["", "", SpecStatus.new(false)] }
      expect(Builds.deliver("dude A", "line")).to be false
    end

    it "is not arrived when the call ran out" do
      stub(Builds).capture { ["", "", nil] }
      expect(Builds.deliver("dude A", "line")).to be false
    end
  end

  describe "encoding" do
    it "reads UTF-8 with no locale" do
      path = File.expand_path("builds.rb", __dir__)
      out, = Open3.capture2("env", "-i", "PATH=#{ENV["PATH"]}", RbConfig.ruby, "-e", "require #{path.inspect}; print Encoding.default_external")
      expect(out).to eq "UTF-8"
    end
  end

  describe "gh" do
    it "raises the first line of the error when gh fails" do
      stub(Builds).capture { ["", "boom\nmore\n", SpecStatus.new(false)] }
      expect { Builds.gh("api") }.to raise_error(RuntimeError, "boom")
    end

    it "raises when the call ran out" do
      stub(Builds).capture { ["", "", nil] }
      expect { Builds.gh("api") }.to raise_error(RuntimeError)
    end
  end

  describe "capture" do
    it "returns the output and the status of a call" do
      out, err, status = Builds.capture("echo", "hi")
      expect([out, err, status.success?]).to eq ["hi\n", "", true]
    end

    context "past the limit" do
      before do
        Builds.send(:remove_const, :LIMIT)
        Builds.const_set(:LIMIT, 1)
      end

      after do
        Builds.send(:remove_const, :LIMIT)
        Builds.const_set(:LIMIT, 120)
      end

      it "kills the call and its children" do
        out, _, status = Builds.capture("sh", "-c", "echo $$; sleep 30")
        expect(status).to be_nil
        expect { Process.kill(0, -out.to_i) }.to raise_error(Errno::ESRCH)
      end
    end
  end
end
