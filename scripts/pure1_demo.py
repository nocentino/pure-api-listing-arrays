#!/usr/bin/env python3

import os
import sys
import json
import requests


BASE = os.environ.get('PURE1_BASE_URL', 'https://api.pure1.purestorage.com')
SUBJECT_TOKEN = os.environ.get('SUBJECT_TOKEN')

if not SUBJECT_TOKEN:
    print('Set SUBJECT_TOKEN environment variable with a JWT subject token')
    sys.exit(2)


def exchange_token(subject_token: str):
    url = BASE.rstrip('/') + '/oauth2/1.0/token'
    headers = {'Content-Type': 'application/x-www-form-urlencoded'}
    data = {
        'grant_type': 'urn:ietf:params:oauth:grant-type:token-exchange',
        'subject_token': subject_token,
        'subject_token_type': 'urn:ietf:params:oauth:token-type:jwt',
    }
    resp = requests.post(url, headers=headers, data=data)
    resp.raise_for_status()
    return resp.json()['access_token']


def list_arrays(access_token: str):
    url = BASE.rstrip('/') + '/api/1.5/arrays'
    headers = {'Authorization': f'Bearer {access_token}', 'Accept': 'application/json'}
    resp = requests.get(url, headers=headers)
    resp.raise_for_status()
    return resp.json()


def list_array_tags(access_token: str):
    """List all array tags from Pure1"""
    url = BASE.rstrip('/') + '/api/1.5/arrays/tags'  # Fixed endpoint
    headers = {'Authorization': f'Bearer {access_token}', 'Accept': 'application/json'}
    resp = requests.get(url, headers=headers)
    resp.raise_for_status()
    return resp.json()


def display_formatted_output(arrays, tags):
    """Display arrays and tags in a formatted way"""
    print("=" * 80)
    print("ARRAYS")
    print("=" * 80)
    
    if 'items' in arrays:
        for array in arrays['items']:
            print(f"\nArray: {array.get('name', 'N/A')}")
            print(f"  ID: {array.get('id', 'N/A')}")
            print(f"  Model: {array.get('model', 'N/A')}")
            print(f"  Version: {array.get('version', 'N/A')}")
            print(f"  Space Used: {array.get('space', {}).get('data_reduction', 'N/A')}")
    
    print("\n" + "=" * 80)
    print("ARRAY TAGS")
    print("=" * 80)
    
    if 'items' in tags:
        # Group tags by array
        tags_by_array = {}
        for tag in tags['items']:
            array_id = tag.get('resource', {}).get('id', 'Unknown')
            array_name = tag.get('resource', {}).get('name', 'Unknown')
            
            if array_name not in tags_by_array:
                tags_by_array[array_name] = []
            
            tags_by_array[array_name].append({
                'key': tag.get('key', 'N/A'),
                'value': tag.get('value', 'N/A'),
                'namespace': tag.get('namespace', 'N/A')
            })
        
        if tags_by_array:
            for array_name, array_tags in sorted(tags_by_array.items()):
                print(f"\nArray: {array_name}")
                for tag in array_tags:
                    print(f"  {tag['namespace']}:{tag['key']} = {tag['value']}")
        else:
            print("\nNo tags found")
    else:
        print("\nNo tags found")


def main():
    # Get access token
    access = exchange_token(SUBJECT_TOKEN)
    
    # Fetch arrays
    print("Fetching arrays...")
    arrays = list_arrays(access)
    
    # Fetch array tags
    print("Fetching array tags...")
    tags = list_array_tags(access)
    
    # Display formatted output
    display_formatted_output(arrays, tags)
    
    # Optionally, also save to JSON files
    print("\n" + "=" * 80)
    print("Saving to JSON files...")
    
    with open('arrays.json', 'w') as f:
        json.dump(arrays, f, indent=2)
        print("Arrays saved to arrays.json")
    
    with open('array_tags.json', 'w') as f:
        json.dump(tags, f, indent=2)
        print("Array tags saved to array_tags.json")


if __name__ == '__main__':
    main()
