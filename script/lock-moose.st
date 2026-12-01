" Keeps the Famix and MooseIDE of the Moose image when MooseCI is loaded.
  A Moose image registers them but not as loaded, so a dependency that asks for them
  (DependencyConstraint asks for MooseIDE and Famix from their development branches)
  would reload part of them and mix two versions. Locked, they are not loaded again. "
Metacello new baseline: 'Famix'; repository: 'github://moosetechnology/Famix:development/src'; lock.
Metacello new baseline: 'MooseIDE'; repository: 'github://moosetechnology/MooseIDE:development/src'; lock.
