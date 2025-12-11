# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MetaManager::PathConverter do
  describe '.to_contracted' do
    it 'converts top-level file path' do
      expanded = '.meta-manager/.file__TOPFILE.ext/styler.json.ld'
      expected = '.meta-manager/mirror/.file__TOPFILE.ext/styler.json.ld'
      
      expect(described_class.to_contracted(expanded)).to eq(expected)
    end

    it 'converts nested file path' do
      expanded = 'TOPFOLDER/.meta-manager/.file__CHILDFILE.ext/styler.json.ld'
      expected = '.meta-manager/mirror/.folder__TOPFOLDER/.file__CHILDFILE.ext/styler.json.ld'
      
      expect(described_class.to_contracted(expanded)).to eq(expected)
    end

    it 'converts nested folder path' do
      expanded = 'TOPFOLDER/.meta-manager/.folder__CHILDFOLDER/styler.json.ld'
      expected = '.meta-manager/mirror/.folder__TOPFOLDER/.folder__CHILDFOLDER/styler.json.ld'
      
      expect(described_class.to_contracted(expanded)).to eq(expected)
    end

    it 'converts deeply nested file path' do
      expanded = 'src/lib/.meta-manager/.file__main.rb/styler.json.ld'
      expected = '.meta-manager/mirror/.folder__src/.folder__lib/.file__main.rb/styler.json.ld'
      
      expect(described_class.to_contracted(expanded)).to eq(expected)
    end

    it 'returns nil for path without .meta-manager' do
      expanded = 'some/random/path.txt'
      expect(described_class.to_contracted(expanded)).to be_nil
    end
  end

  describe '.to_expanded' do
    it 'converts top-level file path' do
      contracted = '.meta-manager/mirror/.file__TOPFILE.ext/styler.json.ld'
      expected = '.meta-manager/.file__TOPFILE.ext/styler.json.ld'
      
      expect(described_class.to_expanded(contracted)).to eq(expected)
    end

    it 'converts nested file path' do
      contracted = '.meta-manager/mirror/.folder__TOPFOLDER/.file__CHILDFILE.ext/styler.json.ld'
      expected = 'TOPFOLDER/.meta-manager/.file__CHILDFILE.ext/styler.json.ld'
      
      expect(described_class.to_expanded(contracted)).to eq(expected)
    end

    it 'converts nested folder path' do
      contracted = '.meta-manager/mirror/.folder__TOPFOLDER/.folder__CHILDFOLDER/styler.json.ld'
      expected = 'TOPFOLDER/.meta-manager/.folder__CHILDFOLDER/styler.json.ld'
      
      expect(described_class.to_expanded(contracted)).to eq(expected)
    end

    it 'converts deeply nested file path' do
      contracted = '.meta-manager/mirror/.folder__src/.folder__lib/.file__main.rb/styler.json.ld'
      expected = 'src/lib/.meta-manager/.file__main.rb/styler.json.ld'
      
      expect(described_class.to_expanded(contracted)).to eq(expected)
    end
  end

  describe 'round-trip conversion' do
    it 'maintains path integrity for top-level files' do
      original = '.meta-manager/.file__README.md/styler.json.ld'
      contracted = described_class.to_contracted(original)
      expanded = described_class.to_expanded(contracted)
      
      expect(expanded).to eq(original)
    end

    it 'maintains path integrity for nested files' do
      original = 'src/lib/.meta-manager/.file__main.rb/linter.json.ld'
      contracted = described_class.to_contracted(original)
      expanded = described_class.to_expanded(contracted)
      
      expect(expanded).to eq(original)
    end

    it 'maintains path integrity for folders' do
      original = 'src/.meta-manager/.folder__lib/docs.json.ld'
      contracted = described_class.to_contracted(original)
      expanded = described_class.to_expanded(contracted)
      
      expect(expanded).to eq(original)
    end
  end
end
