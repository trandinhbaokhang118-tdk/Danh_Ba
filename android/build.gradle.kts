buildscript {
    repositories {
        google() // Kho lưu trữ Google
        mavenCentral() // Maven Central
    }
    dependencies {
        classpath("com.android.tools.build:gradle:8.0.2") // Gradle Plugin
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.8.10") // Kotlin Plugin
        classpath("com.google.gms:google-services:4.3.15") // Google Services Plugin
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
