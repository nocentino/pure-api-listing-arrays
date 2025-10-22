# FlashArrayTags.ps1
# Purpose: Demonstrate setting and querying array tags and listing fleet members
# using the Pure Storage PowerShell SDK (PureStoragePowerShellSDK2).
#
# Prerequisites:
# - Install and import the PureStoragePowerShellSDK2 module (PowerShell Gallery or vendor package).
# - Provide a valid credential object in $Credential before running this script. Example:
#     $Credential = Get-Credential
# - The script uses -IgnoreCertificateError for demo convenience; remove it in production
#   or provide valid CA-signed certificates.
#
# Usage:
#   Open PowerShell (or PowerShell Core), set $Credential, then run:
#     Import-Module PureStoragePowerShellSDK2
#     $Credential = Get-Credential
#     .\FlashArrayTags.ps1

Import-Module PureStoragePowerShellSDK2


# --- Connect to the FlashArray's REST API ---
Write-Output "Establishing a session against the Pure Storage FlashArray..." -ForegroundColor Red
# Connect-Pfa2Array returns an object representing the array session. Provide a
# hostname (or IP) for -EndPoint and a PSCredential object for -Credential.
# -IgnoreCertificateError is included here to allow connection to arrays using
# self-signed certificates; remove it if you have a valid certificate chain.
$FlashArray = Connect-Pfa2Array –EndPoint sn1-x90r2-f06-27.puretec.purestorage.com -Credential $Credential -IgnoreCertificateError -Verbose


# --- Set an array tag on the local array context (batch endpoint) ---
# This mirrors the PowerShell Set-Pfa2ArrayTagBatch cmdlet which calls the
# arrays/tags/batch REST endpoint. Here we set Key='Environment' Value='Production'.
Set-Pfa2ArrayTagBatch –Array $FlashArray –TagKey 'Environment' –TagValue 'Production' -Verbose


## Sample verbose output shown below demonstrates the REST call the SDK makes
## and a successful 200 response payload. The verbose block is left as-is so
## you can see what the underlying REST client returned when this script was
## originally executed in the user's environment.
#VERBOSE: PureStorage.Rest Verbose: 13 : 2025-10-21T21:44:40.5456069Z sn1-x90r2-f06-27.puretec.purestorage.com: Set-Pfa2ArrayTagBatch (__AllParameterSets) Array=sn1-x90r2-f06-27.puretec.purestorage.com TagKey=Environment TagValue=Production Verbose=True
#
#VERBOSE: PureStorage.Rest Verbose: 10 : 2025-10-21T21:44:40.5460206Z PUT https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/arrays/tags/batch [{"key":"Environment","value":"Production"}]
#
#VERBOSE: PureStorage.Rest Verbose: 11 : 2025-10-21T21:44:40.5744147Z PUT https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/arrays/tags/batch 200 28ms {"items":[{"context":{"name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"namespace":"default","value":"Production","resource":{"name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"key":"Environment","copyable":true}]}


# --- List fleet members on the connected array (with a filter) ---
# Get-Pfa2FleetMember lists members of a fleet associated with the array. The
# -Filter parameter accepts an OData-like filter expression; here we exclude two
# example names from the results (this mirrors the original PowerShell snippet).
$FleetMembers = Get-Pfa2FleetMember -Array $FlashArray -Filter "Member.Name!='slc6-fbs200-n3-b35-12' and Member.Name!='sn1-s200-c09-33'" -Verbose
# The next line prints just the member names from the returned object(s).
$FleetMembers.Member.Name


## Sample verbose output for the fleet members REST call (for reference):
#VERBOSE: PureStorage.Rest Verbose: 13 : 2025-10-21T21:45:10.3626488Z sn1-x90r2-f06-27.puretec.purestorage.com: Get-Pfa2FleetMember (__AllParameterSets) Array=sn1-x90r2-f06-27.puretec.purestorage.com Filter=Member.Name!='slc6-fbs200-n3-b35-12' and Member.Name!='sn1-s200-c09-33' Verbose=True
#
#VERBOSE: PureStorage.Rest Verbose: 10 : 2025-10-21T21:45:10.3631451Z GET https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/fleets/members?filter=Member.Name!%3d%27slc6-fbs200-n3-b35-12%27 and Member.Name!%3d%27sn1-s200-c09-33%27 <no body>
#
#VERBOSE: PureStorage.Rest Verbose: 11 : 2025-10-21T21:45:10.3895001Z GET https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/fleets/members 200 26ms {"continuation_token":null,"items":[{"member":{"is_local":false,"resource_type":"remote-arrays","name":"sn1-c60-e12-16","id":"f269a914-00c5-408f-b6ba-a3c4048cdbfd"},"status":"joined","status_details":"","fleet":{"is_local":true,"resource_type":"fleets","name":"fsa-lab-fleet1","id":"9c38723f-10df-4f64-85a4-db32548cc1ea"},"coordinator_of":null},{"member":{"is_local":true,"resource_type":"remote-arrays","name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"status":"joined","status_details":"","fleet":{"is_local":true,"resource_type":"fleets","name":"fsa-lab-fleet1","id":"9c38723f-10df-4f64-85a4-db32548cc1ea"},"coordinator_of":null},{"member":{"is_local":false,"resource_type":"remote-arrays","name":"sn1-x90r2-f06-33","id":"ac5fc11f-8b3b-49a0-8261-43baf50b281b"},"status":"joined","status_details":"","fleet":{"is_local":true,"resource_type":"fleets","name":"fsa-lab-fleet1","id":"9c38723f-10df-4f64-85a4-db32548cc1ea"},"coordinator_of":[{"resource_type":"fleets","name":"fsa-lab-fleet1","id":"9c38723f-10df-4f64-85a4-db32548cc1ea"}]}],"more_items_remaining":false,"total_item_count":null}


# Example output (names printed by the script):
# sn1-c60-e12-16
# sn1-x90r2-f06-27
# sn1-x90r2-f06-33


# --- Query array tags across the fleet contexts ---
# Get-Pfa2ArrayTag can accept a list of context names (array names) to scope the
# query. The -Filter parameter supports queries like "Key='Environment' AND Value='Production'".
# The cmdlet will iterate through the provided contexts and return matching tags.
Get-Pfa2ArrayTag -Array $FlashArray -ContextNames $FleetMembers.Member.Name -Filter "Key='Environment' AND Value='Production'" -Verbose


## Sample verbose output for the arrays/tags query (for reference):
#VERBOSE: PureStorage.Rest Verbose: 13 : 2025-10-21T21:45:18.6963111Z sn1-x90r2-f06-27.puretec.purestorage.com: Get-Pfa2ArrayTag (__AllParameterSets) Array=sn1-x90r2-f06-27.puretec.purestorage.com ContextNames=sn1-c60-e12-16,sn1-x90r2-f06-27,sn1-x90r2-f06-33 Filter=Key='Environment' AND Value='Production' Verbose=True
#
#VERBOSE: PureStorage.Rest Verbose: 10 : 2025-10-21T21:45:18.6966581Z GET https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/arrays/tags?context_names=sn1-c60-e12-16%2csn1-x90r2-f06-27%2csn1-x90r2-f06-33&filter=Key%3d%27Environment%27 AND Value%3d%27Production%27 <no body>
#
#VERBOSE: PureStorage.Rest Verbose: 11 : 2025-10-21T21:45:18.9014690Z GET https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/arrays/tags 200 204ms {"continuation_token":null,"items":[{"context":{"name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"namespace":"default","value":"Production","resource":{"name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"key":"Environment","copyable":true},{"context":{"name":"sn1-x90r2-f06-33","id":"ac5fc11f-8b3b-49a0-8261-43baf50b281b"},"namespace":"default","value":"Production","resource":{"name":"sn1-x90r2-f06-33","id":"ac5fc11f-8b3b-49a0-8261-43baf50b281b"},"key":"Environment","copyable":true}],"more_items_remaining":false,"total_item_count":null}


# Formatted sample output shown after executing the cmdlet:
# Context   : @{Id='081f096d-1c16-42a6-9855-92678d705a1c'; Name='sn1-x90r2-f06-27'}
# Copyable  : True
# Key       : Environment
# Namespace : default
# Resource  : @{Id='081f096d-1c16-42a6-9855-92678d705a1c'; Name='sn1-x90r2-f06-27'}
# Value     : Production
#
# Context   : @{Id='ac5fc11f-8b3b-49a0-8261-43baf50b281b'; Name='sn1-x90r2-f06-33'}
# Copyable  : True
# Key       : Environment
# Namespace : default
# Resource  : @{Id='ac5fc11f-8b3b-49a0-8261-43baf50b281b'; Name='sn1-x90r2-f06-33'}
# Value     : Production
Import-Module PureStoragePowerShellSDK2


# Connect to the FlashArray's REST API
Write-Output "Establishing a session against the Pure Storage FlashArray..." -ForegroundColor Red
$FlashArray = Connect-Pfa2Array –EndPoint sn1-x90r2-f06-27.puretec.purestorage.com -Credential $Credential -IgnoreCertificateError -Verbose

Set-Pfa2ArrayTagBatch –Array $FlashArray –TagKey 'Environment' –TagValue 'Production' -Verbose

##
#VERBOSE: PureStorage.Rest Verbose: 13 : 2025-10-21T21:44:40.5456069Z sn1-x90r2-f06-27.puretec.purestorage.com: Set-Pfa2ArrayTagBatch (__AllParameterSets) Array=sn1-x90r2-f06-27.puretec.purestorage.com TagKey=Environment TagValue=Production Verbose=True
#
#VERBOSE: PureStorage.Rest Verbose: 10 : 2025-10-21T21:44:40.5460206Z PUT https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/arrays/tags/batch [{"key":"Environment","value":"Production"}]
#
#VERBOSE: PureStorage.Rest Verbose: 11 : 2025-10-21T21:44:40.5744147Z PUT https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/arrays/tags/batch 200 28ms {"items":[{"context":{"name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"namespace":"default","value":"Production","resource":{"name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"key":"Environment","copyable":true}]}



$FleetMembers = Get-Pfa2FleetMember -Array $FlashArray -Filter "Member.Name!='slc6-fbs200-n3-b35-12' and Member.Name!='sn1-s200-c09-33'" -Verbose
$FleetMembers.Member.Name


#VERBOSE: PureStorage.Rest Verbose: 13 : 2025-10-21T21:45:10.3626488Z sn1-x90r2-f06-27.puretec.purestorage.com: Get-Pfa2FleetMember (__AllParameterSets) Array=sn1-x90r2-f06-27.puretec.purestorage.com Filter=Member.Name!='slc6-fbs200-n3-b35-12' and Member.Name!='sn1-s200-c09-33' Verbose=True

#VERBOSE: PureStorage.Rest Verbose: 10 : 2025-10-21T21:45:10.3631451Z GET https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/fleets/members?filter=Member.Name!%3d%27slc6-fbs200-n3-b35-12%27 and Member.Name!%3d%27sn1-s200-c09-33%27 <no body>

#VERBOSE: PureStorage.Rest Verbose: 11 : 2025-10-21T21:45:10.3895001Z GET https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/fleets/members 200 26ms {"continuation_token":null,"items":[{"member":{"is_local":false,"resource_type":"remote-arrays","name":"sn1-c60-e12-16","id":"f269a914-00c5-408f-b6ba-a3c4048cdbfd"},"status":"joined","status_details":"","fleet":{"is_local":true,"resource_type":"fleets","name":"fsa-lab-fleet1","id":"9c38723f-10df-4f64-85a4-db32548cc1ea"},"coordinator_of":null},{"member":{"is_local":true,"resource_type":"remote-arrays","name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"status":"joined","status_details":"","fleet":{"is_local":true,"resource_type":"fleets","name":"fsa-lab-fleet1","id":"9c38723f-10df-4f64-85a4-db32548cc1ea"},"coordinator_of":null},{"member":{"is_local":false,"resource_type":"remote-arrays","name":"sn1-x90r2-f06-33","id":"ac5fc11f-8b3b-49a0-8261-43baf50b281b"},"status":"joined","status_details":"","fleet":{"is_local":true,"resource_type":"fleets","name":"fsa-lab-fleet1","id":"9c38723f-10df-4f64-85a4-db32548cc1ea"},"coordinator_of":[{"resource_type":"fleets","name":"fsa-lab-fleet1","id":"9c38723f-10df-4f64-85a4-db32548cc1ea"}]}],"more_items_remaining":false,"total_item_count":null}

sn1-c60-e12-16
sn1-x90r2-f06-27
sn1-x90r2-f06-33

# List all arrays in the fleet by connecting to each array and running the cmdlet Get-Pfa2Array
Get-Pfa2ArrayTag -Array $FlashArray -ContextNames $FleetMembers.Member.Name -Filter "Key='Environment' AND Value='Production'" -Verbose

#VERBOSE: PureStorage.Rest Verbose: 13 : 2025-10-21T21:45:18.6963111Z sn1-x90r2-f06-27.puretec.purestorage.com: Get-Pfa2ArrayTag (__AllParameterSets) Array=sn1-x90r2-f06-27.puretec.purestorage.com ContextNames=sn1-c60-e12-16,sn1-x90r2-f06-27,sn1-x90r2-f06-33 Filter=Key='Environment' AND Value='Production' Verbose=True

#VERBOSE: PureStorage.Rest Verbose: 10 : 2025-10-21T21:45:18.6966581Z GET https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/arrays/tags?context_names=sn1-c60-e12-16%2csn1-x90r2-f06-27%2csn1-x90r2-f06-33&filter=Key%3d%27Environment%27 AND Value%3d%27Production%27 <no body>

#VERBOSE: PureStorage.Rest Verbose: 11 : 2025-10-21T21:45:18.9014690Z GET https://sn1-x90r2-f06-27.puretec.purestorage.com/api/2.44/arrays/tags 200 204ms {"continuation_token":null,"items":[{"context":{"name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"namespace":"default","value":"Production","resource":{"name":"sn1-x90r2-f06-27","id":"081f096d-1c16-42a6-9855-92678d705a1c"},"key":"Environment","copyable":true},{"context":{"name":"sn1-x90r2-f06-33","id":"ac5fc11f-8b3b-49a0-8261-43baf50b281b"},"namespace":"default","value":"Production","resource":{"name":"sn1-x90r2-f06-33","id":"ac5fc11f-8b3b-49a0-8261-43baf50b281b"},"key":"Environment","copyable":true}],"more_items_remaining":false,"total_item_count":null}


Context   : @{Id='081f096d-1c16-42a6-9855-92678d705a1c'; Name='sn1-x90r2-f06-27'}
Copyable  : True
Key       : Environment
Namespace : default
Resource  : @{Id='081f096d-1c16-42a6-9855-92678d705a1c'; Name='sn1-x90r2-f06-27'}
Value     : Production

Context   : @{Id='ac5fc11f-8b3b-49a0-8261-43baf50b281b'; Name='sn1-x90r2-f06-33'}
Copyable  : True
Key       : Environment
Namespace : default
Resource  : @{Id='ac5fc11f-8b3b-49a0-8261-43baf50b281b'; Name='sn1-x90r2-f06-33'}
Value     : Production

