# --- Configuration Variables ---
$TableauServer = "https://tableau.prod-us-west-2.data.wexapps.com"       # e.g., "tableau.company.com" (NO http/https)
$SiteID = "peopleanalyticsdev"                                     # Your Tableau Site ID (Use "" for the Default site) (site names should not spaces)
$PatName = "wextableauserver"
$PatSecret = ""
$OutputCsvFile = "C:\Exports\WorkbookList.csv"  # Final CSV file path

# API Base URL and Headers
$BaseUrl = "https://tableau.prod-us-west-2.data.wexapps.com/api/3.1"     # Use the appropriate API version (3.19 is latest at time of writing)
$Headers = @{}                                   # Initial empty headers

# Function to handle the Sign In process
# --- Updated Get-TableauAuthToken Function (with detailed error capture) ---

function Get-TableauAuthToken {
    param(
        [Parameter(Mandatory=$true)]$BaseUrl,
        [Parameter(Mandatory=$true)]$SiteID,
        [Parameter(Mandatory=$true)]$PatName,
        [Parameter(Mandatory=$true)]$PatSecret
    )

    Write-Host "Attempting to sign in to Tableau Server..."

    $SignInBody = @"
<tsRequest>
    <credentials personalAccessTokenName="$PatName" personalAccessTokenSecret="$PatSecret" >
        <site contentUrl="$SiteID" />
    </credentials>
</tsRequest>
"@
    
    # Use -ErrorVariable to capture the raw error details
    $ErrorDetails = $null
    try {
        $Response = Invoke-RestMethod -Uri "$BaseUrl/auth/signin" -Method Post -Body $SignInBody -ContentType "text/xml" -ErrorVariable ErrorDetails
        $Token = $Response.tsResponse.credentials.token
        $SiteId = $Response.tsResponse.credentials.site.id

        if ($Token) {
            Write-Host "Sign in successful."
            return @{Token=$Token; SiteId=$SiteId}
        } else {
            Write-Error "Sign in failed: Token not found in response."
            return $null
        }
    } catch {
        # --- Start Detailed Error Extraction ---
        Write-Error "Sign In Request Failed (HTTP 400)."
        
        # Check if we successfully captured the raw error response
        if ($ErrorDetails) {
            # Extract the raw response body from the ErrorRecord
            $RawErrorResponse = $ErrorDetails.Exception.Response.GetResponseStream()
            $StreamReader = New-Object System.IO.StreamReader($RawErrorResponse)
            [xml]$TableauErrorXml = $StreamReader.ReadToEnd()

            # Tableau error response structure: tsResponse/error
            $ErrorSummary = $TableauErrorXml.tsResponse.error.summary
            $ErrorDetail = $TableauErrorXml.tsResponse.error.detail
            
            Write-Host "--- Tableau Server Error Details ---" -ForegroundColor Yellow
            Write-Host "Summary: $ErrorSummary" -ForegroundColor Red
            Write-Host "Detail: $ErrorDetail" -ForegroundColor Red
            Write-Host "------------------------------------" -ForegroundColor Yellow
        } else {
             Write-Error "Could not retrieve detailed server error. Raw message: $($_.Exception.Message)"
        }
        # --- End Detailed Error Extraction ---
        
        return $null
    }
}



# Function to handle the Sign Out process
function Invoke-TableauSignOut {
    param(
        [Parameter(Mandatory=$true)]$BaseUrl,
        [Parameter(Mandatory=$true)]$Token
    )

    Write-Host "Attempting to sign out..."
    $Headers = @{"X-Tableau-Auth" = $Token}
    try {
        Invoke-RestMethod -Uri "$BaseUrl/auth/signout" -Method Post -Headers $Headers
        Write-Host "Sign out successful."
    } catch {
        Write-Warning "Sign out failed, but script execution continues: $($_.Exception.Message)"
    }
}

# --- Main Script Execution ---

# 1. Sign In and get Token
$AuthInfo = Get-TableauAuthToken -BaseUrl $BaseUrl -SiteID $SiteID -PatName $PatName -PatSecret $PatSecret

if (-not $AuthInfo) {
    Write-Error "Authentication failed. Exiting script."
    exit 1
}

$Headers = @{"X-Tableau-Auth" = $AuthInfo.Token}

try {
    # 2. Get the list of workbooks for the authenticated site
    Write-Host "Fetching workbook list from site ID: $($AuthInfo.SiteId)..."
    # The Tableau API returns paginated results, we'll fetch them all.
    $Workbooks = @()
    $PageNumber = 1
    $PageSize = 100 # Max page size is 1000, 100 is a safe default

    do {
        # REVISED (Removes the optional 'fields=all' parameter)
	$WorkbooksUri = "$BaseUrl/sites/$($AuthInfo.SiteId)/workbooks?pageSize=$PageSize&pageNumber=$PageNumber"
        $Response = Invoke-RestMethod -Uri $WorkbooksUri -Method Get -Headers $Headers
        $NewWorkbooks = $Response.tsResponse.workbooks.workbook
        
        # Add the retrieved workbooks to the list
        if ($NewWorkbooks -is [System.Array]) {
            $Workbooks += $NewWorkbooks
        } elseif ($NewWorkbooks -ne $null) {
            $Workbooks += @($NewWorkbooks) # Handle single item response
        }

        # Check for pagination
        $TotalAvailable = [int]$Response.tsResponse.pagination.totalAvailable
        $PageIndex = [int]$Response.tsResponse.pagination.pageNumber
        $TotalPages = [math]::Ceiling($TotalAvailable / $PageSize)

        Write-Host "Fetched page $PageIndex of $TotalPages ($($Workbooks.Count) total workbooks so far)..."
        $PageNumber++

    } while ($PageNumber -le $TotalPages)

    # 3. Process and Export the data to a CSV file
    Write-Host "Processing and exporting $($Workbooks.Count) workbooks..."

    $WorkbookData = $Workbooks | Select-Object @{Name='Name'; Expression={$_.Name}},
                                                @{Name='ID'; Expression={$_.Id}},
                                                @{Name='Project'; Expression={$_.project.Name}},
                                                @{Name='Owner'; Expression={$_.owner.Name}},
                                                @{Name='ContentUrl'; Expression={$_.ContentUrl}}

    $WorkbookData | Export-Csv -Path $OutputCsvFile -NoTypeInformation

    Write-Host "---"
    Write-Host "**SUCCESS!** The workbook list has been saved to: $OutputCsvFile"
    Write-Host "Total Workbooks Found: $($Workbooks.Count)"
    Write-Host "---"

} catch {
    Write-Error "An error occurred during API call: $($_.Exception.Message)"
} finally {
    # 4. Sign Out
    if ($AuthInfo) {
        Invoke-TableauSignOut -BaseUrl $BaseUrl -Token $AuthInfo.Token
    }
}