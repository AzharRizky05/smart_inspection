buildscript {
    repositories {
        google()
        mavenCentral()
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Mengubah lokasi folder build agar berada di root Flutter project
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)

// Set build directory untuk setiap subproject
subprojects {
    val newSubprojectBuildDir: Directory =
        newBuildDir.dir(project.name)

    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// Pastikan module app dievaluasi terlebih dahulu
subprojects {
    project.evaluationDependsOn(":app")
}

// Task clean untuk menghapus build folder
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}