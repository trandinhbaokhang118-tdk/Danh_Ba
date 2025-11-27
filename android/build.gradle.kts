buildscript {
    repositories {
        google() // Kho lưu trữ Google
        mavenCentral() // Maven Central
    }
    dependencies {
    // Align Android Gradle Plugin with settings.gradle.kts (supports JDK 21)
    classpath("com.android.tools.build:gradle:8.7.3")
    // Align Kotlin Gradle plugin with settings.gradle.kts (jvmTarget 21 support)
    classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:2.1.0")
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
