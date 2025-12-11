# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MetaManager::Config do
  describe '.initialize_config' do
    it 'creates a configuration file' do
      described_class.initialize_config(
        sc_uri: 'https://github.com/user/repo.git',
        tool_prefix: 'style',
        tool_uri: 'https://github.com/user/tool.git'
      )

      expect(File.exist?('.meta-manager/config.json')).to be true
    end

    it 'creates configuration with correct structure' do
      described_class.initialize_config(
        sc_uri: 'https://github.com/user/repo.git',
        tool_prefix: 'style',
        tool_uri: 'https://github.com/user/tool.git'
      )

      config = described_class.load
      expect(config.state).to eq('EXPANDED')
      expect(config.sc_uri).to eq('https://github.com/user/repo.git')
      expect(config.tool_prefixes).to eq(['style'])
    end
  end

  describe '.load' do
    context 'when config file exists' do
      before do
        described_class.initialize_config(
          sc_uri: 'https://github.com/user/repo.git',
          tool_prefix: 'style',
          tool_uri: 'https://github.com/user/tool.git'
        )
      end

      it 'loads the configuration' do
        config = described_class.load
        expect(config).to be_a(MetaManager::Config)
        expect(config.state).to eq('EXPANDED')
      end
    end

    context 'when config file does not exist' do
      it 'raises an error' do
        expect { described_class.load }.to raise_error(/Configuration file not found/)
      end
    end

    context 'when config file has invalid JSON' do
      before do
        FileUtils.mkdir_p('.meta-manager')
        File.write('.meta-manager/config.json', 'invalid json')
      end

      it 'raises an error' do
        expect { described_class.load }.to raise_error(/Invalid JSON/)
      end
    end
  end

  describe '#update_state' do
    before do
      described_class.initialize_config(
        sc_uri: 'https://github.com/user/repo.git',
        tool_prefix: 'style',
        tool_uri: 'https://github.com/user/tool.git'
      )
    end

    it 'updates the state to CONTRACTED' do
      config = described_class.load
      config.update_state('CONTRACTED')
      
      reloaded_config = described_class.load
      expect(reloaded_config.state).to eq('CONTRACTED')
    end

    it 'updates the state to EXPANDED' do
      config = described_class.load
      config.update_state('CONTRACTED')
      config.update_state('EXPANDED')
      
      reloaded_config = described_class.load
      expect(reloaded_config.state).to eq('EXPANDED')
    end

    it 'raises an error for invalid state' do
      config = described_class.load
      expect { config.update_state('INVALID') }.to raise_error(/Invalid state/)
    end
  end

  describe '#tool_prefixes' do
    it 'returns array of prefixes for single tool' do
      described_class.initialize_config(
        sc_uri: 'https://github.com/user/repo.git',
        tool_prefix: 'style',
        tool_uri: 'https://github.com/user/tool.git'
      )

      config = described_class.load
      expect(config.tool_prefixes).to eq(['style'])
    end
  end
end
