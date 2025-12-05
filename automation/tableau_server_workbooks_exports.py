import csv
import subprocess
import os

# --- Configuration Variables ---
CSV_FILE_PATH = "C:\Exports\Workbooks list\WORKBOOK_LIST.CSV"
EXPORT_FOLDER = r"C:\Exports"  # Using raw string (r"...") is best for Windows paths
SITE_NAME = "Fleet"    # REPLACE with your actual Tableau Site Name

# Ensure the export folder exists
if not os.path.exists(EXPORT_FOLDER):
    print(f"Creating export directory: {EXPORT_FOLDER}")
    os.makedirs(EXPORT_FOLDER)

print(f"--- Starting tabcmd export process for site: {SITE_NAME} ---")

try:
    # 1. Open and read the CSV file
    with open(CSV_FILE_PATH, mode='r', newline='', encoding='utf-8') as file:
        # We use csv.DictReader to easily access columns by name (if you include a header)
        # or stick to csv.reader if no header, and skip the first row (header)
        csv_reader = csv.reader(file)
        
        # Optional: Skip the header row if you used the suggested CSV format
        # next(csv_reader, None) # Uncomment this if your CSV has a header row
        
        # Iterate over each row in the CSV
        for i, row in enumerate(csv_reader):
            # Ensure the row has at least two columns
            if len(row) < 2:
                print(f"Skipping row {i+1}: Not enough columns found.")
                continue

            # Assign values from the two columns
            workbook_name = row[0].strip()  # Column 1: Name on Server
            export_file_name = row[1].strip()      # Column 2: Desired Local File Name

            if not workbook_name or not export_file_name:
                print(f"Skipping row {i+1}: Workbook name or export file name is empty.")
                continue

            # 2. Construct the tabcmd command
            # tabcmd get "/workbooks/<WORKBOOK_NAME>.twbx" -f "C:\Exports\<EXPORT_FILE_NAME>.twbx" ...
            
            # Input path on Tableau Server
            server_path = f"/workbooks/{workbook_name}.twbx"
            
            # Output file path on local machine (Appends .twbx to the custom export name)
            local_file_path = os.path.join(EXPORT_FOLDER, f"{export_file_name}.twbx")
            
            # Construct the full command as a list
            tabcmd_command = [
                "tabcmd", 
                "get", 
                server_path, 
                "-f", 
                local_file_path,
                "-t", 
                SITE_NAME, 
                "--no-certcheck"
            ]

            print(f"\n-> Executing command for server workbook: **{workbook_name}** (Saving as: **{export_file_name}.twbx**)")

            # 3. Execute the command using subprocess.run
            result = subprocess.run(
                tabcmd_command, 
                capture_output=True, 
                text=True, 
                check=False,
                shell=True
            )

            # 4. Check the execution result
            if result.returncode == 0:
                print(f"   SUCCESS: Exported to {local_file_path}")
            else:
                print(f"   FAILURE: tabcmd returned error code {result.returncode}")
                print(f"   Error for workbook: {workbook_name}")
                if result.stderr:
                    print(f"   STDERR: {result.stderr.strip()}")
                
except FileNotFoundError:
    print(f"ERROR: The file '{CSV_FILE_PATH}' was not found.")
except Exception as e:
    print(f"An unexpected error occurred: {e}")

print("\n--- Export process finished ---")