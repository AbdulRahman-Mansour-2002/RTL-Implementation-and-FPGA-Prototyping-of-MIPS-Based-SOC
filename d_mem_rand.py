mem_content   = "mem_content.txt"

# Open the file in write mode
with open(mem_content, "w") as file:
    # Write numbers from 1 to 4096, each on a new line
    for i in range(0, 1024*28):
        file.write(f"{0:02X}\n")