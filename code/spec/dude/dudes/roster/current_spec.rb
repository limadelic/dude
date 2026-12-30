require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/current'

module Dude
  module Dudes
    describe Roster::Current do
      let(:registry) { Object.new }
      let(:ids) do
        {
          'dude' => 'uuid-dude',
          'code' => 'uuid-code',
          'dude.kent' => 'uuid-kent',
          'code ⑂ feature' => 'uuid-fork',
          '' => 'uuid-empty'
        }
      end
      let(:id) { described_class.new(registry).call(**fields) }

      before { stub(registry).dude_id { |name| ids[name] } }

      context 'when the session name is a dude' do
        let(:fields) { { session_name: 'dude' } }

        it('gives its id') { expect(id).to eq 'uuid-dude' }
      end

      context 'when the session name has a dot' do
        let(:fields) { { session_name: 'dude.kent' } }

        it('gives the id of that dude') { expect(id).to eq 'uuid-kent' }
      end

      context 'when the session name is a fork' do
        let(:fields) { { session_name: 'code ⑂ feature' } }

        it('gives the id of the fork') { expect(id).to eq 'uuid-fork' }
      end

      context 'when the title is a dude' do
        let(:fields) { { customTitle: 'code' } }

        it('gives its id') { expect(id).to eq 'uuid-code' }
      end

      context 'when the agent name is a dude' do
        let(:fields) { { agentName: 'dude' } }

        it('gives its id') { expect(id).to eq 'uuid-dude' }
      end

      context 'when the session name, the title and the agent name are dudes' do
        let(:fields) do
          { session_name: 'dude', customTitle: 'code', agentName: 'dude.kent' }
        end

        it('takes the session name') { expect(id).to eq 'uuid-dude' }
      end

      context 'when only the title and the agent name are dudes' do
        let(:fields) do
          { session_name: 'moth', customTitle: 'code', agentName: 'dude.kent' }
        end

        it('takes the title') { expect(id).to eq 'uuid-code' }
      end

      context 'when only the title is a dude and there is no agent name' do
        let(:fields) { { session_name: 'moth', customTitle: 'code' } }

        it('takes the title') { expect(id).to eq 'uuid-code' }
      end

      context 'when only the agent name is a dude' do
        let(:fields) do
          { session_name: 'moth', customTitle: 'gnat', agentName: 'dude.kent' }
        end

        it('takes the agent name') { expect(id).to eq 'uuid-kent' }
      end

      context 'when the session name is no dude' do
        let(:fields) { { session_name: 'moth' } }

        it('gives nothing') { expect(id).to be_nil }
      end

      context 'when no name is a dude' do
        let(:fields) do
          { session_name: 'moth', customTitle: 'gnat', agentName: 'wasp' }
        end

        it('gives nothing') { expect(id).to be_nil }
      end

      context 'with no names' do
        let(:fields) { {} }

        it('gives nothing') { expect(id).to be_nil }
      end

      context 'when every name is nil' do
        let(:fields) { { session_name: nil, customTitle: nil, agentName: nil } }

        it('gives nothing') { expect(id).to be_nil }
      end

      context 'when the session name is empty' do
        let(:fields) { { session_name: '' } }

        it('gives nothing') { expect(id).to be_nil }
      end
    end
  end
end
