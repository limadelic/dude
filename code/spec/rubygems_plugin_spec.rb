require_relative '../lib/dude/start/uninstall'

RSpec.describe 'rubygems plugin' do
  let(:uninstaller) { Object.new }
  let(:spec) { Object.new }
  let(:gem_name) { 'duder' }
  let(:run) { hook.call(uninstaller) }

  let(:hook) do
    block = nil
    stub(Gem).pre_uninstall { |&hook| block = hook }
    load File.expand_path('../lib/rubygems_plugin.rb', __dir__)
    block
  end

  before do
    stub(uninstaller).spec { spec }
    stub(spec).name { gem_name }
  end

  context 'when one duder is installed' do
    before do
      stub(Gem::Specification).find_all_by_name('duder') { [:one] }
      mock(Dude::Start::Uninstall).run
    end

    it('runs the uninstall') { run }
  end

  context 'when two duders are installed' do
    before do
      stub(Gem::Specification).find_all_by_name('duder') { [:one, :two] }
      stub(Dude::Start::Uninstall).run
    end

    after { received(Dude::Start::Uninstall).run.with_any_args.times(0).call }

    it('skips the uninstall') { run }

    it('is quiet') { expect { run }.not_to output.to_stderr }
  end

  context 'when another gem is removed' do
    let(:gem_name) { 'other' }

    before do
      dont_allow(Gem::Specification).find_all_by_name
      stub(Dude::Start::Uninstall).run
    end

    after { received(Dude::Start::Uninstall).run.with_any_args.times(0).call }

    it('skips the uninstall') { run }
  end

  context 'when the uninstall fails' do
    before do
      stub(Gem::Specification).find_all_by_name('duder') { [:one] }
      mock(Dude::Start::Uninstall).run { raise "boom\nmore" }
    end

    it('warns the first line of the error') do
      expect { run }.to output("dude uninstall: boom\n").to_stderr
    end
  end
end
