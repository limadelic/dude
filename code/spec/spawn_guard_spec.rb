require_relative 'spec_helper'
require_relative 'guards/dude/shell'

SPAWN_WAYS = [
  ['spawn claude', 'Process', :spawn, ['claude'], 'blocked spawn: claude'],
  ['spawn path', 'Process', :spawn, ['/x/claude'], 'blocked spawn: /x/claude'],
  [
    'spawn env hash', 'Process', :spawn, [{ 'A' => '1' }, 'security'],
    'blocked spawn: {"A" => "1"} security'
  ],
  [
    'spawn argv', 'Process', :spawn, [%w[claude claude]],
    'blocked spawn: claude claude'
  ],
  [
    'spawn shell', 'Process', :spawn, ['cd / && claude agents'],
    'blocked spawn: cd / && claude agents'
  ],
  [
    'spawn sh -c', 'Process', :spawn, ['sh', '-c', 'claude'],
    'blocked spawn: sh -c claude'
  ],
  ['exec claude', 'Process', :exec, ['claude'], 'blocked exec: claude'],
  ['Process.fork', 'Process', :fork, [], 'blocked fork: '],
  ['Kernel spawn', nil, :spawn, ['claude'], 'blocked spawn: claude'],
  ['Kernel system', nil, :system, ['claude'], 'blocked system: claude'],
  [
    'system shell', nil, :system, ['cd / && claude agents'],
    'blocked system: cd / && claude agents'
  ],
  ['system env', nil, :system, ['env claude'], 'blocked system: env claude'],
  ['system quoted', nil, :system, ['"claude"'], 'blocked system: "claude"'],
  ['system semi', nil, :system, ['ls;claude'], 'blocked system: ls;claude'],
  ['exec path', nil, :exec, ['/x/claude'], 'blocked exec: /x/claude'],
  ['backticks', nil, :'`', ['claude agents'], 'blocked `: claude agents'],
  ['Kernel fork', nil, :fork, [], 'blocked fork: '],
  ['IO.popen', 'IO', :popen, ['claude'], 'blocked popen: claude'],
  [
    'Open3.capture2', 'Open3', :capture2, ['claude'],
    'blocked capture2: claude'
  ],
  [
    'Open3.capture2e', 'Open3', :capture2e, ['claude'],
    'blocked capture2e: claude'
  ],
  [
    'Open3.capture3', 'Open3', :capture3, ['claude'],
    'blocked capture3: claude'
  ],
  ['Open3.popen2', 'Open3', :popen2, ['claude'], 'blocked popen2: claude'],
  ['Open3.popen2e', 'Open3', :popen2e, ['claude'], 'blocked popen2e: claude'],
  ['Open3.popen3', 'Open3', :popen3, ['claude'], 'blocked popen3: claude'],
  [
    'Open3.pipeline', 'Open3', :pipeline, [%w[claude agents]],
    'blocked pipeline: claude agents'
  ],
  [
    'Open3.pipeline_r', 'Open3', :pipeline_r, [%w[claude agents]],
    'blocked pipeline_r: claude agents'
  ],
  [
    'Open3.pipeline_w', 'Open3', :pipeline_w, [%w[claude agents]],
    'blocked pipeline_w: claude agents'
  ],
  [
    'Open3.pipeline_rw', 'Open3', :pipeline_rw, [%w[claude agents]],
    'blocked pipeline_rw: claude agents'
  ],
  [
    'Open3.pipeline_start', 'Open3', :pipeline_start, [%w[claude agents]],
    'blocked pipeline_start: claude agents'
  ],
  ['PTY.spawn', 'PTY', :spawn, ['claude'], 'blocked spawn: claude'],
  [
    'transcript scan', 'Process', :spawn, ['/no/dude', 'transcript', 'scan'],
    'blocked spawn: /no/dude transcript scan'
  ]
]

SPAWN_LETS = [
  ['ruby with a file', 'Process', :spawn, ['ruby', '-v']],
  ['git with args', nil, :system, ['git', 'status']],
  ['a path under .claude', 'Process', :spawn, ['/x/.claude/dude']],
  ['a folder named claude', 'Process', :spawn, ['/x/claude/dude']],
  ['a bin/dude line', nil, :system, ['/x/bin/dude agents']],
  ['an env hash named claude', 'Process', :spawn, [{ 'claude' => '1' }, 'ls']],
  ['true with options', 'Process', :spawn, ['true', { out: File::NULL }]]
]

module Spec
  describe SpawnGuard do
    let(:through) { Through.new }

    before { SpawnGuard.through = through }
    after { SpawnGuard.through = Through.new }

    def way(owner, name, args, &block)
      (owner ? Object.const_get(owner) : self).send(name, *args, &block)
    end

    def ls(&block) = way('Process', :spawn, ['ls'], &block)

    def private?(name) = Kernel.private_method_defined?(name)

    describe 'refuses' do
      let(:error) { SpawnGuardError }

      before { dont_allow(through).call }

      SPAWN_WAYS.each do |label, *call, msg|
        it(label) { expect { way(*call) }.to raise_error(error, msg) }
      end
    end

    describe 'lets' do
      before { mock(through).call.with_any_args }

      SPAWN_LETS.each do |label, *call|
        it(label) { expect { way(*call) }.not_to raise_error }
      end
    end

    describe 'the way through' do
      before { mock(through).call(anything, Process, 'ls') { |*, &b| b.call } }

      it('gives back what it returns') { expect(ls { :done }).to be :done }
    end

    describe 'a fork from an allowed caller' do
      before { mock(through).call(anything, Process) { :forked } }

      it('goes to the way through') { expect(ForkCaller.start).to be :forked }
    end

    describe 'a fork by caller path' do
      def forking?(path) = SpawnGuard.forking_user?(path)

      it('lets shell fork') { expect(forking?('dude/shell.rb')).to be true }
      it('refuses launcher') do
        expect(forking?('pomo/launcher.rb')).to be false
      end

      it('refuses another file') do
        expect(forking?('pomo/state.rb')).to be false
      end
    end

    it('keeps system private') { expect(private?(:system)).to be true }
  end
end
