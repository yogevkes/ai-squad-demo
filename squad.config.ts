import { SquadConfig } from '@bradygaster/squad';

export default {
  models: {
    // Prioritize Anthropic models for Claude Pro users
    premium: ['claude-3-opus-20240229', 'claude-3-sonnet-20240229'],
    standard: ['claude-3-sonnet-20240229', 'claude-3-haiku-20240307'],
    fast: ['claude-3-haiku-20240307', 'claude-3-sonnet-20240229'],
    // Auto-select based on task complexity: premium for complex reasoning, 
    // standard for code/analysis, fast for simple tasks
    fallbackChain: ['standard', 'fast', 'premium']
  },
  
  routing: {
    rules: [
      {
        workType: 'security-review',
        agents: ['@worf'],
        confidence: 'high'
      },
      {
        workType: 'infrastructure',
        agents: ['@belanna'],
        confidence: 'high'
      },
      {
        workType: 'code-implementation',
        agents: ['@data', '@scribe'],
        confidence: 'high'
      },
      {
        workType: 'documentation',
        agents: ['@seven'],
        confidence: 'high'
      },
      {
        workType: 'triage',
        agents: ['@picard'],
        confidence: 'high'
      }
    ]
  },
  
  casting: {
    universeAllowlist: [
      'Star Trek TNG',
      'Star Trek Voyager',
      'Star Trek DS9'
    ],
    overflowStrategy: 'queue'
  },
  
  governance: {
    eagerByDefault: false,
    scribeAutoRuns: true,
    allowRecursiveSpawn: false,
    // Cost optimization for Claude Pro usage
    maxTokensPerRequest: 4000,
    enableTokenTracking: true,
    preferLocalModels: false,
    useAnthropicTierOptimization: true
  },
  
  platforms: {
    vscode: {
      autoOpenFiles: true
    },
    cli: {
      interactive: false
    }
  },

  // Anthropic Claude Pro integration settings
  anthropic: {
    // Use Claude Pro subscription models without API keys
    useClaudePro: true,
    
    // Automatic model selection based on agent task type
    agentModelMapping: {
      '@picard': 'standard',  // Triage and coordination
      '@data': 'standard',    // Code implementation  
      '@belanna': 'standard', // Infrastructure tasks
      '@seven': 'fast',       // Documentation and research
      '@worf': 'premium',     // Security analysis (complex reasoning)
      '@ralph': 'fast',       // Monitoring and simple tasks
      '@scribe': 'fast'       // Logging and documentation
    },
    
    // Task complexity-based model selection
    taskModelMapping: {
      'security-review': 'premium',
      'complex-reasoning': 'premium', 
      'code-implementation': 'standard',
      'infrastructure': 'standard',
      'documentation': 'fast',
      'triage': 'fast',
      'monitoring': 'fast'
    }
  }
} satisfies SquadConfig;
