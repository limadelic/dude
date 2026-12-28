require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/store'

describe Dude::Disk::Store do
  include RR::DSL

  let(:store) { described_class.new('/dew') }

  describe 'state' do
    let(:text) { '{"last": 1}' }

    before { stub(File).read('/dew/disk.json') { text } }

    it('is the file') { expect(store.state).to eq('last' => 1) }

    context 'with a broken file' do
      let(:text) { '{' }

      it('is empty') { expect(store.state).to eq({}) }
    end

    context 'with no file' do
      before { stub(File).read('/dew/disk.json') { raise Errno::ENOENT } }

      it('is empty') { expect(store.state).to eq({}) }
    end
  end

  describe 'dudes' do
    let(:text) { '{"silos": {"walter": {}}}' }

    before { stub(File).read('/dew/roster.json') { text } }

    it('come from the roster') { expect(store.dudes).to eq('walter' => {}) }

    context 'with the dudes key' do
      let(:text) { '{"dudes": {"walter": {}}}' }

      it('come from the roster') { expect(store.dudes).to eq('walter' => {}) }
    end

    context 'with an empty roster' do
      let(:text) { '{}' }

      it('are none') { expect(store.dudes).to eq({}) }
    end
  end

  describe 'write' do
    let(:name) { 'disk.log' }
    let(:text) { "b\n" }
    let(:temp) { "/dew/#{name}.#{Process.pid}.tmp" }

    before do
      mock(File).write(temp, text)
      mock(File).rename(temp, "/dew/#{name}")
    end

    context 'with a state' do
      let(:name) { 'disk.json' }
      let(:text) { "{\n  \"last\": 1\n}" }

      it('saves it whole') { store.save('last' => 1) }
    end

    context 'with a full log' do
      let(:text) { "#{"a\n" * 199}b\n" }

      before { stub(File).readlines('/dew/disk.log') { ["a\n"] * 200 } }

      it('keeps two hundred lines') { store.log(["b\n"]) }
    end

    context 'with no log' do
      before { stub(File).readlines('/dew/disk.log') { raise Errno::ENOENT } }

      it('starts one') { store.log(["b\n"]) }
    end
  end

  context 'with no lines' do
    before { dont_allow(File).write }

    it('leaves the log') { expect(store.log([])).to be_nil }
  end
end
