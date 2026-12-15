#!/usr/bin/env python3
"""Run after `flutter create --org com.creditpremium --project-name credit_premium --platforms=android .`
Patches android/app/build.gradle: package id, minSdk 23, desugaring, release signing. Idempotent."""
import re, sys, pathlib

p = pathlib.Path("android/app/build.gradle")
if not p.exists():
    sys.exit("android/app/build.gradle not found (use Flutter 3.27.x, Groovy gradle files)")
s = p.read_text()
s = s.replace("com.creditpremium.credit_premium", "com.creditpremium.app")

if "key.properties" not in s:
    block = ('\ndef keystoreProperties = new Properties()\n'
             'def keystorePropertiesFile = rootProject.file("key.properties")\n'
             'if (keystorePropertiesFile.exists()) {\n'
             '    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n'
             '}\n\n')
    # must come AFTER the plugins {} block
    m = re.search(r"plugins\s*\{.*?\n\}\n", s, re.S)
    s = s[:m.end()] + block + s[m.end():] if m else block + s

s = re.sub(r"minSdk(Version)?\s*=?\s*(flutter\.minSdkVersion|\d+)", "minSdk = 23", s)

if "coreLibraryDesugaringEnabled" not in s:
    s = re.sub(r"(compileOptions\s*\{)", r"\1\n        coreLibraryDesugaringEnabled true", s, count=1)

if "desugar_jdk_libs" not in s:
    if re.search(r"^dependencies\s*\{", s, re.M):
        s = re.sub(r"^(dependencies\s*\{)", r"\1\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'", s, count=1, flags=re.M)
    else:
        s += "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'\n}\n"

if "signingConfigs {" not in s:
    signing = '''    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
'''
    s = re.sub(r"(\n\s*buildTypes\s*\{)", "\n" + signing + r"\1", s, count=1)
    s = re.sub(r"signingConfig\s*=?\s*signingConfigs\.debug", "signingConfig signingConfigs.release", s)

p.write_text(s)
print("android/app/build.gradle patched")
