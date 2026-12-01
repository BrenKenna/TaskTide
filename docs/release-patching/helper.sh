#!/bin/bash


# Generate passkey
python passgen.py --password-length 64 --amount 18 | sort -R | cut -f 2
PASS_KEY=$(cat .secret/passKey)


# Check paper
docker run --rm \
  --volume "$PWD:/data" \
  --workdir /data \
  --user "$(id -u):$(id -g)" \
  --env JOURNAL=joss \
  openjournals/inara \
  -o pdf,html,jats,crossref \
  paper/paper.md
  

#####################################################
#####################################################
##
## 1). Configure Maven Central Release
##
## e354bbf3c47f28654b80cbc8b85904d1765b9698
##
#####################################################
#####################################################


# Initialize required variables
REPO="https://github.com/BrenKenna/TaskTide.git"
COMMIT="e354bbf3c47f28654b80cbc8b85904d1765b9698"
DATE="2026-08-19"
VERSION="v0.9.0"

# Configure active release
mkdir -p $DATE $VERSION && cd $DATE
git clone $REPO ./

git switch --detach $COMMIT


# Assemble task tide
cd tasktide
./gradlew assemble && ls -lht tasktide/build/distributions/tasktide-0.9.0.zip

mv tasktide/build/distributions/tasktide-0.9.0.zip ../../v0.9.0/
cd ../../v0.9.0/
md5sum tasktide-0.9.0.zip > tasktide-0.9.0.zip.md5sum

cp tasktide/build/resources/main/log4j2.xml ../../v0.9.0/
cp tasktide/build/resources/main/splash.txt ../../v0.9.0/
cp tasktide/build/resources/main/META-INF/* ../../v0.9.0/ 

cd ../
rm -fr $DATE

# Sign the fingerprint and push
cd $VERSION
openssl dgst -sha256 tasktide-0.9.0.zip | \
    awk '{print $2 " tasktide-0.9.0.zip"}' \
> SHA256SUMS

gpg --detach-sign --output tasktide-0.9.0.zip.sig tasktide-0.9.0.zip

gh release upload $VERSION \
    SHA256SUMS \
    tasktide-0.9.0.zip.sig

'''
BUILD SUCCESSFUL in 42s
24 actionable tasks: 24 execute

tasktide/build/distributions/tasktide-0.9.0.zip

cc0f9f6243f45e9d1eacdb4405a0eff6 tasktide-0.9.0.zip

Successfully uploaded 1 asset to v0.9.0
'''


#################################################################
#################################################################
##
## 2). Notes Landmark Buggey Historical Commits
##
## These note how the use-cases lead to developmental features
##
## Candidates: Zip motivation of each reflects use-cases
## 239a7c2bf04ff0a0907b6bd3ad649aa9649f62d6, 26/02/19 <- Current
## e51273c4f82cff76535604b430a29e844d8d3853, 25/10/24 <- Leader Election
## 3f0b538d9bc5d97d2874b5494008443e999c9671, 25/08/18 <- Manager CQRS
##
#################################################################
#################################################################


# Initialize required variables
REPO="https://github.com/BrenKenna/TaskTide.git"
COMMIT="239a7c2bf04ff0a0907b6bd3ad649aa9649f62d6"
DATE="2026-02-19"
VERSION="v0.9.1-historical"


# Configure active release
mkdir -p $DATE $VERSION
cd $DATE
git clone $REPO ./

git switch --detach $COMMIT


# Assemble task tide
export JAVA_HOME="/c/Program Files/Java/jdk-17"
export PATH="$JAVA_HOME/bin:$PATH"
cd tasktide
./gradlew assemble


# Package artifacts
mkdir tmp
mv tasktide/build/distributions/tasktide*zip tmp/
for i in $(find "tasktide/build/resources" -type f)
do
    mv $i tmp/
done

tar -czvf \
    ../../$VERSION/tasktide-engine_worker-web_api-motivation.tar.gz \
    -C tmp/ .

# Clear repo dir
cd ../../
rm -fr $DATE


# Upload artifacts
cd $VERSION

# Sign the fingerprint and push
cd $VERSION

rm -f SHA256SUMS && touch SHA256SUMS
for i in $(ls *gz)
do
    HASH=$(openssl dgst -sha256 $i | awk '{print $2}')
    echo "$HASH $i" >> SHA256SUMS
    gpg --detach-sign --output $i.sig $i
done

gh release upload $VERSION \
    SHA256SUMS \
    *sig




gh release upload $VERSION $(ls *gz)

'''

Successfully uploaded 3 assets to v0.9.1-historical

Not worried about CI failure with worker hitting OOM, workflow is consistent
https://github.com/BrenKenna/TaskTide/actions/runs/35018523089/job/104548299555
'''



#################################################################
#################################################################
##
## 3). Dependabot Version Bumps + Security Alerts
##
## Resolves breaking bump of yasson-3.0.3 to x.x.4 noticed
##    from jersey-bom-3.1.+8
##
## PR = https://github.com/BrenKenna/TaskTide/pull/15
## Commit = 24211ee
##
#################################################################
#################################################################


# Initialize required variables
REPO="https://github.com/BrenKenna/TaskTide.git"
COMMIT="b6e4b9e07ff635bc42772098de6fc3fe389f3ee3"
DATE="2026-09-16"
VERSION="v0.9.2"


# Check sums and signs the local test zip
cd docs/release-patching/

openssl dgst -sha256 * | \
    cut -d \= -f 2,1 | \
    sed -e 's/SHA2-256//g' -e 's/(//g' -e 's/)//g' -e 's/=//g' | \
    grep -v "SHA256" \
> SHA256SUMS

gpg \
    --detach-sign \
    --output tasktide-0.9.2.zip.sig \
    tasktide-0.9.2.zip


# Upload release docs
gh release \
    upload \
    $VERSION \
    *



#################################################################
#################################################################
##
## 3). ItemStore & TUI Code Clean
##
## Commit = 056c0db54e4f044025ccf8d84947117db4f05950
##
#################################################################
#################################################################


# Initialize required variables
REPO="https://github.com/BrenKenna/TaskTide.git"
COMMIT="056c0db54e4f044025ccf8d84947117db4f05950"
DATE="2026-10-05"
VERSION="v1.0.0"


# Assemble TaskTide
cd tasktide
./gradlew assemble && \
    ls -lht tasktide/build/distributions/tasktide-1.0.0.zip
cd ../


# Check sums and signs the local test zip
mkdir -p docs/release-patching/$VERSION/resources
cp \
    ./tasktide/tasktide/build/distributions/tasktide-1.0.0.zip \
    ./docs/release-patching/$VERSION/

mv \
    ./tasktide/tasktide/build/resources/main/* \
    ./docs/release-patching/$VERSION/resources/

cd docs/release-patching/$VERSION/


# Verify JAR
unzip tasktide-1.0.0.zip && \
    cd tasktide-1.0.0
./bin/tasktide --help



# Sanity check with simple examples
./bin/tasktide \
    manager \
        --method "Add" \
        --step-name "ShortRunningJobs" \
        --workflow-name "Simple Examples" \
        --target "STEP"

./bin/tasktide \
    manager \
        --method "Add" \
        --step-name "SleepJobs" \
        --workflow-name "Simple Examples" \
        --target "STEP"


# Configure workload
rm -f \
    ./short-running-nested-tasks.txt && \
    touch \
        ./short-running-nested-tasks.txt

for i in $( echo -e "2 4 6 8 10 12" )
do
    echo -e \
        "ShortRunningJobs-$i|/usr/bin/time -v seq|$i,$i" \
    >> ./short-running-nested-tasks.txt
done

./bin/tasktide \
    manager \
        --method "Import" \
        --delimiter "|" \
        --nested-delimiter "," \
        --target "WORKITEM" \
        --step-name "ShortRunningJobs" \
        --target-file ./short-running-nested-tasks.txt


# Verify that tasks are processable
./bin/tasktide \
    engine \
        --target "WORKITEM" \
        --step-name "ShortRunningJobs" \
        --execution-policy "BATCH" \
        --worker-pool-size "2" \
        --worker-window-size "5" \
        --item-task-threads "2" \
        --result-set-size "5" \



# Package resources
cd ./config/
tar -czvf ../../tasktide-resources.tar.gz ./*


# Generate sha-256 sums
openssl dgst -sha256 * | \
    cut -d \= -f 2,1 | \
    sed -e 's/SHA2-256//g' -e 's/(//g' -e 's/)//g' -e 's/=//g' | \
    grep -v "SHA256" \
> SHA256SUMS


# Sign resources & zip
gpg \
    --detach-sign \
    --output tasktide-1.0.0.zip.sig \
    tasktide-1.0.0.zip

gpg \
    --detach-sign \
    --output tasktide-resources.tar.gz.sig \
    tasktide-resources.tar.gz


# Upload release docs
gh release \
    upload \
    $VERSION \
    *



#################################################################
#################################################################
##
## 4). JSON SerDe Handling
##
## Commit = https://github.com/BrenKenna/TaskTide/commit/274984d16f10853379afe5940ec328c03e7c36a3
## PR = https://github.com/BrenKenna/TaskTide/pull/87
## 
#################################################################
#################################################################


# Initialize required variables
REPO="https://github.com/BrenKenna/TaskTide.git"
COMMIT="274984d16f10853379afe5940ec328c03e7c36a3"
DATE="2026-12-01"
VERSION="v1.1.0"


# Assemble TaskTide
cd tasktide
./gradlew clean assemble

ls -lht \
    tasktide/build/distributions/tasktide-1.1.0.zip
cd ../


# Check sums and signs the local test zip
mkdir -p \
    docs/release-patching/$VERSION/resources
cp \
    ./tasktide/tasktide/build/distributions/tasktide-1.1.0.zip \
    ./docs/release-patching/$VERSION/

mv \
    ./tasktide/tasktide/build/resources/main/* \
    ./docs/release-patching/$VERSION/resources/

cd docs/release-patching/$VERSION/


# Verify JAR
unzip tasktide-1.1.0.zip && \
    cd tasktide-1.1.0

./bin/tasktide \
    --help



# Sanity check with simple examples
./bin/tasktide \
    manager \
        --method "Add" \
        --step-name "ShortRunningJobs" \
        --workflow-name "Simple Examples" \
        --target "STEP"


./bin/tasktide \
    manager \
        --method "Add" \
        --step-name "SleepJobs" \
        --workflow-name "Simple Examples" \
        --target "STEP"



# Configure workload
rm -f \
    ./short-running-nested-tasks.txt && \
    touch \
        ./short-running-nested-tasks.txt

for i in $( echo -e "2 4 6 8 10 12" )
do
    echo -e \
        "ShortRunningJobs-$i|seq|$i,$i" \
    >> ./short-running-nested-tasks.txt
done

./bin/tasktide \
    manager \
        --method "Import" \
        --delimiter "|" \
        --nested-delimiter "," \
        --target "WORKITEM" \
        --step-name "ShortRunningJobs" \
        --target-file ./short-running-nested-tasks.txt


# Verify that tasks are processable
./bin/tasktide \
    engine \
        --target "WORKITEM" \
        --step-name "ShortRunningJobs" \
        --execution-policy "BATCH" \
        --worker-pool-size "2" \
        --worker-window-size "5" \
        --item-task-threads "2" \
        --result-set-size "0"



# Package resources
cd ./config/
tar -czvf ../tasktide-resources.tar.gz ./*


# Generate sha-256 sums
openssl dgst -sha256 * | \
    cut -d \= -f 2,1 | \
    sed -e 's/SHA2-256//g' -e 's/(//g' -e 's/)//g' -e 's/=//g' | \
    grep -v "SHA256" \
> SHA256SUMS


# Sign resources & zip
gpg \
    --detach-sign \
    --output tasktide-1.0.0.zip.sig \
    tasktide-1.1.0.zip

gpg \
    --detach-sign \
    --output tasktide-resources.tar.gz.sig \
    tasktide-resources.tar.gz


# Upload release docs
gh release \
    upload \
    $VERSION \
    *



