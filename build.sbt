ThisBuild / version := "0.1.0"
ThisBuild / scalaVersion := "2.12.18"
ThisBuild / organization := "org.hummingbird"

val spinalVersion = "1.11.0"
val spinalCore = "com.github.spinalhdl" %% "spinalhdl-core" % spinalVersion
val spinalLib = "com.github.spinalhdl" %% "spinalhdl-lib" % spinalVersion
val spinalIdslPlugin = compilerPlugin(
  "com.github.spinalhdl" %% "spinalhdl-idsl-plugin" % spinalVersion
)

lazy val Hummingbird = (project in file("."))
  .settings(
    name := "Hummingbird",
    libraryDependencies ++= Seq(spinalCore, spinalLib, spinalIdslPlugin),
    libraryDependencies += "org.scalanlp" %% "breeze" % "1.0",
    libraryDependencies += "org.scalatest" %% "scalatest" % "3.2.18",
    libraryDependencies += "org.yaml" % "snakeyaml" % "1.33",
    dependencyOverrides += "org.scala-lang.modules" %% "scala-xml" % "2.1.0"
  )

fork := true