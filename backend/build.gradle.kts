import org.gradle.api.tasks.testing.logging.TestExceptionFormat

plugins {
    java
    id("org.springframework.boot") version "4.2.1"
    id("io.spring.dependency-management") version "1.1.7"
    id("com.diffplug.spotless") version "8.12.0"
}

group = "uz.bytheway"
version = "0.1.0"

java {
    toolchain { languageVersion = JavaLanguageVersion.of(25) }
}

repositories { mavenCentral() }

dependencyManagement {
    imports { mavenBom("org.springframework.modulith:spring-modulith-bom:2.2.0") }
}

dependencies {
    implementation("org.springframework.boot:spring-boot-starter-webmvc")
    implementation("org.springframework.boot:spring-boot-starter-validation")
    implementation("org.springframework.boot:spring-boot-starter-data-jpa")
    implementation("org.springframework.boot:spring-boot-starter-liquibase")
    implementation("org.hibernate.orm:hibernate-spatial") // PostGIS ustunlarini entity'ga bog'laydi
    implementation("org.springframework.boot:spring-boot-starter-security-oauth2-resource-server")
    implementation("org.springframework.boot:spring-boot-starter-websocket") // ochiq ilovaga yangilik yetkazadi
    implementation("org.springframework.boot:spring-boot-starter-actuator")
    implementation("org.springframework.modulith:spring-modulith-starter-core")
    implementation("org.springframework.modulith:spring-modulith-starter-jdbc") // hodisa qayta yonishda yo'qolmaydi
    implementation("org.springdoc:springdoc-openapi-starter-webmvc-ui:3.3.0")
    implementation("net.coobird:thumbnailator:0.4.21") // profil rasmini EXIF burilishi bilan kichraytiradi
    runtimeOnly("org.postgresql:postgresql")

    testImplementation("org.springframework.boot:spring-boot-starter-webmvc-test")
    testImplementation("org.springframework.boot:spring-boot-starter-security-test")
    testImplementation("org.springframework.boot:spring-boot-testcontainers")
    testImplementation("org.springframework.modulith:spring-modulith-starter-test")
    testImplementation("org.testcontainers:testcontainers-postgresql")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

spotless {
    java {
        googleJavaFormat().aosp()
        removeUnusedImports()
    }
}

tasks.withType<JavaCompile> { options.compilerArgs.addAll(listOf("-Xlint:all,-processing,-serial", "-Werror")) }

tasks.test {
    useJUnitPlatform()
    // CI'da hisobot fayli saqlanmaydi, xato sababi logning o'zida ko'rinishi kerak
    testLogging.exceptionFormat = TestExceptionFormat.FULL
}

tasks.named<Jar>("jar") { enabled = false }
