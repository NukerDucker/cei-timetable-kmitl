<script lang="ts" generics="T extends string">
  import { onMount } from 'svelte'
  import { cn } from '$lib/utils'

  interface Props {
    items: readonly { id: T; label: string }[]
    value: T
    /** Accessible name for the radio group. */
    label: string
    onchange: (id: T) => void
    /** Optional warm-up hook fired on hover, focus, or touch. */
    onprefetch?: (id: T) => void
    class?: string
  }

  let { items, value, label, onchange, onprefetch, class: className = '' }: Props = $props()

  let container: HTMLDivElement
  let pill: HTMLSpanElement | undefined = $state()
  let positioned = false

  /* tabs-sliding: measure the active button and tween the pill to it. */
  function positionPill(animate: boolean): void {
    const active = container?.querySelector<HTMLButtonElement>('[aria-pressed="true"]')
    if (!active || !pill) return
    if (!animate) pill.style.transition = 'none'
    pill.style.width = `${active.offsetWidth}px`
    pill.style.transform = `translateX(${active.offsetLeft}px)`
    if (!animate) {
      void pill.offsetWidth // commit the snap before re-enabling transitions
      pill.style.transition = ''
    }
  }

  $effect(() => {
    value // re-run when the selection changes
    if (!pill) return
    positionPill(positioned)
    positioned = true
  })

  onMount(() => {
    if (typeof ResizeObserver === 'undefined') return
    const observer = new ResizeObserver(() => positionPill(false))
    observer.observe(container)
    return () => observer.disconnect()
  })

  const ITEM_CLASS =
    'relative z-[1] inline-flex min-h-11 shrink-0 items-center justify-center rounded-lg px-3 text-[0.78rem] font-medium transition-colors min-[901px]:min-h-8 min-[901px]:px-2.5 min-[901px]:text-xs'

  function itemClass(active: boolean): string {
    return cn(ITEM_CLASS, active ? 'text-foreground' : 'text-muted-foreground hover:text-foreground')
  }
</script>

<div
  bind:this={container}
  class={cn('relative flex shrink-0 gap-0.5 rounded-xl bg-muted p-0.5', className)}
  role="group"
  aria-label={label}
>
  <span class="t-seg-pill" bind:this={pill} aria-hidden="true"></span>
  {#each items as item (item.id)}
    {@const prefetch = onprefetch ? () => onprefetch(item.id) : undefined}
    <button
      type="button"
      class={itemClass(value === item.id)}
      aria-pressed={value === item.id}
      onclick={() => onchange(item.id)}
      onpointerenter={prefetch}
      onfocus={prefetch}
      ontouchstart={prefetch}
    >
      {item.label}
    </button>
  {/each}
</div>
