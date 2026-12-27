require_relative '../spec_helper'
require 'dude/commit/linter'

describe Dude::Commit::Linter, '#pass?' do
  include RR::DSL

  let(:shell) { Object.new }

  context 'with ruby' do
    let(:sut) { described_class.new(%w[lib/foo.rb], :ruby, shell: shell) }

    before do
      mock(shell).system(
        'bundle exec rubocop lib/foo.rb > /dev/null 2>&1'
      ) { true }
    end

    it('passes when rubocop passes') { expect(sut.pass?).to eq true }
  end

  context 'with ruby and rubocop failing' do
    let(:sut) { described_class.new(%w[lib/foo.rb], :ruby, shell: shell) }

    before do
      mock(shell).system(
        'bundle exec rubocop lib/foo.rb > /dev/null 2>&1'
      ) { false }
    end

    it('fails when rubocop fails') { expect(sut.pass?).to eq false }
  end

  context 'with no platform' do
    let(:sut) { described_class.new(%w[lib/foo.rb], shell: shell) }

    before do
      mock(shell).system(
        'bundle exec rubocop lib/foo.rb > /dev/null 2>&1'
      ) { true }
    end

    it('runs rubocop with no platform') { expect(sut.pass?).to eq true }
  end

  context 'with two ruby files' do
    let(:sut) do
      described_class.new(%w[lib/a.rb lib/b.rb], :ruby, shell: shell)
    end

    before do
      mock(shell).system(
        'bundle exec rubocop lib/a.rb lib/b.rb > /dev/null 2>&1'
      ) { true }
    end

    it('runs rubocop on two files in order') { expect(sut.pass?).to eq true }
  end

  context 'with elixir' do
    let(:sut) { described_class.new(%w[lib/foo.rb], :elixir, shell: shell) }

    before do
      mock(shell).system(
        'mix credo lib/foo.rb > /dev/null 2>&1'
      ) { true }
    end

    it('passes when credo passes') { expect(sut.pass?).to eq true }
  end

  context 'with dotnet' do
    let(:sut) { described_class.new(%w[lib/foo.rb], :dotnet, shell: shell) }

    before do
      mock(shell).system(
        'dotnet format --verify-no-changes > /dev/null 2>&1'
      ) { true }
    end

    it('passes when dotnet format passes') { expect(sut.pass?).to eq true }
  end

  context 'with node' do
    let(:sut) { described_class.new(%w[lib/foo.rb], :node, shell: shell) }

    before do
      mock(shell).system(
        'npm run lint > /dev/null 2>&1'
      ) { true }
    end

    it('passes when npm lint passes') { expect(sut.pass?).to eq true }
  end

  context 'with no shell given' do
    let(:sut) { described_class.new(%w[lib/foo.rb], :ruby) }

    before do
      mock(Kernel).system(
        'bundle exec rubocop lib/foo.rb > /dev/null 2>&1'
      ) { true }
    end

    it('runs rubocop via Kernel by default') { expect(sut.pass?).to eq true }
  end
end
