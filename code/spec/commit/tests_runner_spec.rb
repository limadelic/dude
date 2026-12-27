require_relative '../spec_helper'
require_relative "../../lib/dude/commit/tests_runner"

describe Dude::Commit::TestsRunner, '#pass?' do
  include RR::DSL

  let(:shell) { Object.new }
  let(:files) { %w[spec/foo_spec.rb] }

  context 'with ruby' do
    let(:sut) { described_class.new(files, :ruby, shell: shell) }

    before do
      mock(shell).system(
        'bundle exec rspec spec/foo_spec.rb > /dev/null 2>&1'
      ) { true }
    end

    it('passes when rspec passes') { expect(sut.pass?).to eq true }
  end

  context 'with ruby and rspec failing' do
    let(:sut) { described_class.new(files, :ruby, shell: shell) }

    before do
      mock(shell).system(
        'bundle exec rspec spec/foo_spec.rb > /dev/null 2>&1'
      ) { false }
    end

    it('fails when rspec fails') { expect(sut.pass?).to eq false }
  end

  context 'with elixir' do
    let(:sut) { described_class.new(files, :elixir, shell: shell) }

    before do
      mock(shell).system(
        'mix test spec/foo_spec.rb > /dev/null 2>&1'
      ) { true }
    end

    it('passes when mix test passes') { expect(sut.pass?).to eq true }
  end

  context 'with dotnet' do
    let(:sut) { described_class.new(files, :dotnet, shell: shell) }

    before do
      mock(shell).system('dotnet test > /dev/null 2>&1') { true }
    end

    it('passes when dotnet test passes') { expect(sut.pass?).to eq true }
  end

  context 'with node' do
    let(:sut) { described_class.new(files, :node, shell: shell) }

    before do
      mock(shell).system('npm test > /dev/null 2>&1') { true }
    end

    it('passes when npm test passes') { expect(sut.pass?).to eq true }
  end

  context 'with no platform' do
    let(:sut) { described_class.new(files, shell: shell) }

    before do
      mock(shell).system(
        'bundle exec rspec spec/foo_spec.rb > /dev/null 2>&1'
      ) { true }
    end

    it('runs rspec with no platform') { expect(sut.pass?).to eq true }
  end

  context 'with two files' do
    let(:files) { %w[spec/a_spec.rb spec/b_spec.rb] }
    let(:sut) { described_class.new(files, :ruby, shell: shell) }

    before do
      mock(shell).system(
        'bundle exec rspec spec/a_spec.rb spec/b_spec.rb > /dev/null 2>&1'
      ) { true }
    end

    it('runs rspec on two files in order') { expect(sut.pass?).to eq true }
  end

  context 'with no shell given' do
    let(:sut) { described_class.new(files, :ruby) }

    before do
      mock(Kernel).system(
        'bundle exec rspec spec/foo_spec.rb > /dev/null 2>&1'
      ) { true }
    end

    it('runs rspec via Kernel by default') { expect(sut.pass?).to eq true }
  end
end
