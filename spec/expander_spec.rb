# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MetaManager::Expander do
  before do
    MetaManager::Config.initialize_config(
      sc_uri: 'https://github.com/user/repo.git',
      tool_prefix: 'style',
      tool_uri: 'https://github.com/user/tool.git'
    )
  end

  describe '#execute' do
    context 'when repository is in CONTRACTED state' do
      before do
        config = MetaManager::Config.load
        config.update_state('CONTRACTED')
        
        # Create mirror structure with metadata files
        FileUtils.mkdir_p('.meta-manager/mirror/.file__README.md')
        File.write('.meta-manager/mirror/.file__README.md/styler.json.ld', '{"color": "red"}')
        
        FileUtils.mkdir_p('.meta-manager/mirror/.folder__src/.file__main.rb')
        File.write('.meta-manager/mirror/.folder__src/.file__main.rb/styler.json.ld', '{"color": "blue"}')
      end

      it 'expands metadata to distributed locations' do
        expander = described_class.new
        expander.execute

        expect(File.exist?('.meta-manager/.file__README.md/styler.json.ld')).to be true
        expect(File.exist?('src/.meta-manager/.file__main.rb/styler.json.ld')).to be true
      end

      it 'updates state to EXPANDED' do
        expander = described_class.new
        expander.execute

        config = MetaManager::Config.load
        expect(config.state).to eq('EXPANDED')
      end

      it 'removes mirror directory after expansion' do
        expander = described_class.new
        expander.execute

        expect(Dir.exist?('.meta-manager/mirror')).to be false
      end

      it 'preserves metadata content' do
        expander = described_class.new
        expander.execute

        content = File.read('.meta-manager/.file__README.md/styler.json.ld')
        expect(content).to eq('{"color": "red"}')
      end
    end

    context 'when repository is already in EXPANDED state' do
      it 'raises an error' do
        expander = described_class.new
        expect { expander.execute }.to raise_error(/already in EXPANDED state/)
      end
    end

    context 'when mirror directory does not exist' do
      before do
        config = MetaManager::Config.load
        config.update_state('CONTRACTED')
      end

      it 'raises an error' do
        expander = described_class.new
        expect { expander.execute }.to raise_error(/Mirror directory not found/)
      end
    end

    context 'when mirror is empty' do
      before do
        config = MetaManager::Config.load
        config.update_state('CONTRACTED')
        FileUtils.mkdir_p('.meta-manager/mirror')
      end

      it 'completes successfully' do
        expander = described_class.new
        expect { expander.execute }.not_to raise_error
      end

      it 'updates state to EXPANDED' do
        expander = described_class.new
        expander.execute

        config = MetaManager::Config.load
        expect(config.state).to eq('EXPANDED')
      end
    end
  end
end
