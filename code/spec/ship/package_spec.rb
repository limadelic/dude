require_relative '../../lib/ship'

class Ship
  describe Package do
    let(:shell) { Object.new }
    let(:sut) { described_class.new('abc123', shell) }
    let(:folder) { '/x' }
    let(:calls) { [] }
    let(:built) { sut.build(folder, 5) }
    let(:gem_path) { '/x/code/duder-0.2.6.5.gem' }
    let(:spec_file) { '/x/code/duder.gemspec' }
    let(:gemspec) do
      "Gem::Specification.new do |s|\n  s.version = '0.2.6'\nend\n"
    end
    let(:stamped) do
      "Gem::Specification.new do |s|\n" \
        "  s.version = '0.2.6.5'\n" \
        "  s.metadata['commit'] = 'abc123'\nend\n"
    end
    let(:top) { ['git rev-parse', ['git', 'rev-parse', '--show-toplevel'], {}] }
    let(:archive) do
      args = ['git', '-C', '/repo', 'archive', '-o', '/x/dude.tar', 'abc123']
      ['git archive', [*args, 'code'], {}]
    end
    let(:unpack) { ['tar', ['tar', '-x', '-C', '/x', '-f', '/x/dude.tar'], {}] }
    let(:gem_call) do
      ['gem build', ['gem', 'build', 'duder.gemspec'], { chdir: '/x/code' }]
    end

    before do
      stub(shell).run do |step, *command, **options|
        calls << [step, command, options]
        step == 'git rev-parse' ? "/repo\n" : ''
      end
      stub(Dude::Files).read(spec_file) { gemspec }
    end

    describe '#build' do
      before { mock(Dude::Files).write(spec_file, stamped) }
      before { built }

      it('gives the gem path') { expect(built).to eq [gem_path, '0.2.6.5'] }

      it('finds the top of the repo') { expect(calls).to include(top) }

      it('archives the code of the commit') do
        expect(calls).to include(archive)
      end

      it('unpacks the archive') { expect(calls).to include(unpack) }

      it('builds the gem in the code') { expect(calls).to include(gem_call) }
    end

    describe 'the default files' do
      let(:plain) { described_class.new('abc123', shell) }
      let(:version) { plain.build(folder, 5).last }

      before do
        stub(Dude::Files).read(spec_file) { gemspec }
        stub(Dude::Files).write { true }
      end

      it('reads through File') { expect(version).to eq '0.2.6.5' }
    end
  end
end
