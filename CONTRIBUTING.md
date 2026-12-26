# Contributing to PortraitEQ

## Report a problem

Search [GitHub Issues](https://github.com/Sidharth-MH1998/portraitEQ_skin/issues) for an existing report. If you open a new issue, include:

- Your PortraitEQ, Rainmeter, and Windows versions.
- The affected skin, layout, or setting.
- The steps to reproduce the problem, what you expected, and what happened.
- Relevant lines from **Rainmeter → About → Log**, if available. Remove personal file paths, precise location, and track information before posting screenshots or logs.

For a feature request, describe what you want to do and which skin it affects.

## Submit a change

1. Fork the repository, create a branch, and follow the [source installation instructions](README.md#install-from-source).
2. Make changes in `PortraitEQ/` for skins and shared resources, or in `Layouts/` for the starter layout. Keep generated caches and local settings out of the pull request.
3. Refresh the affected skin in Rainmeter and check the behavior you changed. For layout edits, load the starter layout and check the widget positions. For changes to packaging or included files, run the [installer build](README.md#build-the-installer) and open the resulting package in Rainmeter Skin Installer to check its contents.
4. Open a pull request describing the change and how you checked it. Include a screenshot for visible changes when it helps reviewers.
