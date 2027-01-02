require_relative '../features/support/tag/fixture_log'

module Spec
  RSpec.describe FixtureLog do
    let(:sut) { Object.new.extend(FixtureLog) }
    let(:tag) { '@roster:x' }
    let(:rel) { 'code/features/support/fixtures/homes/y/x' }
    let(:full) { File.expand_path(rel, File.expand_path('../..', __dir__)) }
    let(:log) { sut.tap { _1.log_fixture(tag, full) } }
    let(:twice) { log.tap { _1.log_fixture(tag, full) } }

    let(:json) { JSON.parse(log.log_json) }

    it('has no json at first') { expect(sut.log_json).to be_nil }
    it('logs a root path') { expect(log.fixture_log[tag]).to eq([rel]) }
    it('keeps each path once') { expect(twice.fixture_log[tag]).to eq([rel]) }
    it('gives the log as json') { expect(json).to eq(tag => [rel]) }
  end
end
