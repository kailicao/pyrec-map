## Explanation

**Purpose.** `STEPSAVE` keeps the model as it is at the start of a time step, and puts it back when the step fails to converge, so that [MAIN](main.f.md) can retry the step with half its length. It came with the step retry (pull request [#78](https://github.com/yreclab/yrec/pull/78), Dec 7, 2026), in a file of its own so that `main.f` holds only the two calls and the retry's logic.

**How it fits.**
- **Inputs and outputs:** `MAIN`'s own variables, as arguments (the profiles, the composition, the rotation's variables, the envelope triangle, the zones, the luminosities, the steps, and the flags), and, through modules, the previous model (`OLDMOD_MOD`, `ENTROP_MOD`), `JCZ`, `TAUCZ`, `SAGE`, `LMDOT`, and `LDIFY`. All are read when saving and written when restoring.
- **Who calls it:** only `MAIN`: to save, just before label 15, at the start of each step ([main.f, line 697](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L697)), and to restore, at label 15, when the step is to be retried ([main.f, line 713](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L713)).
- **What it calls:** nothing.

**The method.** `LRESTORE` chooses the direction: false copies every variable into a local of the same name with `SV` added; true copies it back ([line 151](https://github.com/yreclab/yrec/blob/9568e13/src/stepsave.f#L151)). The copies are locals kept by a blanket `SAVE`, so they outlive the call, and one save serves all five retries of a step. The end-of-card flags `LSOUND` and `LPULSE` are not among them: `MAIN` keeps and restores those itself, since it saves them earlier in the step.

**Design.** What a step changes and this routine does not hold would carry over from the failed attempt into the retry, so a new variable that a step changes has to be added here in both branches.

### STEPSAVE

With `LRESTORE` false, saves the model at the start of the step; with it true, restores it for a retry.
