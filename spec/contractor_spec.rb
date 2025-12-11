# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MetaManager::Contractor do
  before do
    MetaManager::Config.initialize_config(
      sc_uri: 'https://github.com/user/repo.git',
      tool_prefix: 'style',
      tool_uri: 'https://github.com/user/tool.git'
    )
  end

  describe '#execute' do
    context 'when repository is in EXPANDED state' do
      before do
        # Create expanded structure with metadata files
        FileUtils.mkdir_p('.meta-manager/.file__README.md')
        File.write('.meta-manager/.file__README.md/styler.json.ld', '{"color": "red"}')
        
        FileUtils.mkdir_p('src')
        FileUtils.mkdir_p('src/.meta-manager/.file__main.rb')
        File.write('src/.meta-manager/.file__main.rb/styler.json.ld', '{"color": "blue"}')
      end

      it 'contracts metadata to mirror directory' do
        contractor = described_class.new
        contractor.execute

        expect(File.exist?('.meta-manager/mirror/.file__README.md/styler.json.ld')).to be true
        expect(File.exist?('.meta-manager/mirror/.folder__src/.file__main.rb/styler.json.ld')).to be true
      end

      it 'updates state to CONTRACTED' do
        contractor = described_class.new
        contractor.execute

        config = MetaManager::Config.load
        expect(config.state).to eq('CONTRACTED')
      end

      it 'removes distributed .meta-manager directories' do
        contractor = described_class.new
        contractor.execute

        expect(Dir.exist?('src/.meta-manager')).to be false
      end

      it 'preserves metadata content' do
        contractor = described_class.new
        contractor.execute

        content = File.read('.meta-manager/mirror/.file__README.md/styler.json.ld')
        expect(content).to eq('{"color": "red"}')
      end

      it 'keeps root .meta-manager directory' do
        contractor = described_class.new
        contractor.execute

        expect(Dir.exist?('.meta-manager')).to be true
      end
    end

    context 'when repository is already in CONTRACTED state' do
      before do
        config = MetaManager::Config.load
        config.update_state('CONTRACTED')
      end

      it 'raises an error' do
        contractor = described_class.new
        expect { contractor.execute }.to raise_error(/already in CONTRACTED state/)
      end
    end

    context 'when no metadata files exist' do
      it 'completes successfully' do
        contractor = described_class.new
        expect { contractor.execute }.not_to raise_error
      end

      it 'updates state to CONTRACTED' do
        contractor = described_class.new
        contractor.execute

        config = MetaManager::Config.load
        expect(config.state).to eq('CONTRACTED')
      end

      it 'creates mirror directory' do
        contractor = described_class.new
        contractor.execute

        expect(Dir.exist?('.meta-manager/mirror')).to be true
      end
    end

    context 'with deeply nested metadata' do
      before do
        FileUtils.mkdir_p('src/lib/utils')
        FileUtils.mkdir_p('src/lib/utils/.meta-manager/.file__helper.rb')
        File.write('src/lib/utils/.meta-manager/.file__helper.rb/styler.json.ld', '{"color": "green"}')
      end

      it 'contracts deeply nested metadata correctly' do
        contractor = described_class.new
        contractor.execute

        expected_path = '.meta-manager/mirror/.folder__src/.folder__lib/.folder__utils/.file__helper.rb/styler.json.ld'
        expect(File.exist?(expected_path)).to be true
      end
    end
  end
end
