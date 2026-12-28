export type Where = { note: string | null; stamp: number; pick: number | null }

declare module 'claude-code' {
  interface PluginState {
    'a101-prompts': { where: Shaped<Where> }
  }
}
