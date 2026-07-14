"""Public API for rules_astro.

    load("@rules_astro//astro:defs.bzl", "astro_site", "astro_dev")

`astro_site` runs `astro build` as a hermetic Bazel action and captures the
static output as a TreeArtifact (default `dist/`). `astro_dev` wraps `astro dev`
as a `bazel run` target for local iteration.

Both are thin wrappers over aspect_rules_js: the consumer sets up node_modules
via `npm.npm_translate_lock` + `npm_link_all_packages` and passes the linked
`astro` bin as `tool`. Keeping the wrapper thin means Astro upgrades are just an
npm lockfile bump — no rule changes.

STATUS: first pass. Validate the `tool` label + `chdir` against the consuming
repo's aspect_rules_js version before relying on RBE execution.
"""

load("@aspect_rules_js//js:defs.bzl", "js_run_binary", "js_run_devserver")

def astro_site(
        name,
        srcs,
        config = "astro.config.mjs",
        data = [],
        astro_bin = "//:node_modules/astro/dir",
        out_dir = "dist",
        chdir = None,
        env = {},
        **kwargs):
    """Build an Astro site into a static output directory.

    Args:
      name: target name; the produced directory is `<name>` (an out_dir TreeArtifact).
      srcs: site sources (src/**, public/**) — typically a glob.
      config: astro config file (default astro.config.mjs).
      data: extra runtime inputs (generated content like features.json, og cards).
      astro_bin: the linked astro binary target from node_modules.
      out_dir: Astro's build output dir (default "dist").
      chdir: dir to run from (defaults to the target's package).
      env: extra environment for the build.
      **kwargs: passed through (visibility, tags, ...).
    """
    js_run_binary(
        name = name,
        srcs = srcs + [config] + data,
        tool = astro_bin,
        args = ["build"],
        chdir = chdir or native.package_name(),
        out_dirs = [out_dir],
        env = env,
        # Astro build is deterministic given inputs; safe to cache remotely.
        **kwargs
    )

def astro_dev(name, srcs, config = "astro.config.mjs", data = [], astro_bin = "//:node_modules/astro/dir", **kwargs):
    """`bazel run //site:dev` -> a local Astro dev server."""
    js_run_devserver(
        name = name,
        srcs = srcs + [config] + data,
        tool = astro_bin,
        args = ["dev"],
        chdir = native.package_name(),
        **kwargs
    )
