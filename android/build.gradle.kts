// 1. Plugins block with your system's required versions
plugins {
    // This must match the version in your error: 8.11.1
    id("com.android.application") version "8.11.1" apply false
    
    // This must match the version in your error: 2.2.20
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
    
    // Latest stable version for Google Services (Firebase)
    id("com.google.gms.google-services") version "4.4.2" apply false 
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 2. Custom Build Directory logic (Standard for modern Flutter projects)
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// 3. Clean Task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}