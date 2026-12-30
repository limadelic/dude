require_relative '../../../../spec_helper'
require 'dude/interface/grammar/names/forgotten_move'

module Dude
  module Interface
    module Grammar
      describe Names::ForgottenMove do
        let(:roster) { { 'otter' => {}, 'lime.birch' => {} } }
        let(:registry) { Object.new }

        before { stub(registry).roster { roster } }

        def check(args)
          described_class.new(args, registry).check!
        rescue Refusal => e
          e.message
        end

        {
          %w[otter dom plum] => 'move it with: dude otter mv dom plum',
          ['@otter', 'dom', 'plum'] => 'move it with: dude otter mv dom plum',
          %w[birch dom plum] => 'move it with: dude birch mv dom plum'
        }.each do |args, text|
          it("refuses #{args}") { expect(check(args)).to eq(text) }
        end

        [
          %w[otter mv dom plum], %w[dom plum], %w[nope dom plum],
          %w[on dom plum], %w[new dom plum], %w[cat dom plum],
          %w[otter dom ls], ['otter', 'dom plum']
        ].each do |args|
          it("lets #{args} pass") { expect(check(args)).to be_nil }
        end

        context 'with a role of two dudes' do
          let(:roster) { { 'lime.birch' => {}, 'fig.birch' => {} } }

          it('lets birch pass') { expect(check(%w[birch dom plum])).to be_nil }
        end

        context 'with a full name and a role of it' do
          let(:roster) { { 'otter' => {}, 'fig.otter' => {} } }
          let(:move) { 'move it with: dude otter mv dom plum' }

          it('refuses') { expect(check(%w[otter dom plum])).to eq(move) }
        end
      end
    end
  end
end
